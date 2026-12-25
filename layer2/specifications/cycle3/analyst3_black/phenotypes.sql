with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
ev as (
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v
  join idx on idx.person_id = v.person_id
  where v.visit_start_date >= idx.index_date
),
lk as (
  select exists (select 1 from @cdm.measurement where visit_occurrence_id is not null) as mlink,
         exists (select 1 from @cdm.observation where visit_occurrence_id is not null) as olink
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
),
org as (
  select concept_id from @cdm.concept
  where vocabulary_id = 'SNOMED' and concept_class_id = 'Organism'
    and concept_id not in (37017134, 45770553, 4249826)
),
bct as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730,
                                3007827, 3006673, 3027759, 3024543, 3009171, 1470017, 1469621, 4107893)
),
gct as (
  select concept_id from bct
  union
  select concept_id from @cdm.concept
  where concept_id in (0, 3002619, 3024461, 3042936, 3013867, 3011298, 3024447, 3000494, 3000372, 3036944)
),
bsp as (
  select s.specimen_id from @cdm.specimen s
  where s.specimen_concept_id in
        (select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4001225)
),
pos as (
  select concept_id from @cdm.concept
  where concept_id in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994)
),
lnk0 as (
  select 'measurement'::varchar as t1, m.measurement_id::bigint as id1,
         lower(c.concept_name)::varchar as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join @cdm.concept c on c.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation', o.observation_id::bigint, lower(c.concept_name), o.observation_event_id::bigint
  from @cdm.observation o
  join @cdm.concept c on c.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select lower(c1.concept_name), f.fact_id_1::bigint, lower(c2.concept_name), f.fact_id_2::bigint
  from @cdm.fact_relationship f
  join @cdm.concept c1 on c1.concept_id = f.domain_concept_id_1
  join @cdm.concept c2 on c2.concept_id = f.domain_concept_id_2
),
lnk1 as (
  select case when t1 like 'measurement%' then 'M' when t1 like 'observation%' then 'O'
              when t1 like 'specimen%' then 'S' when t1 like 'condition%' then 'C' else 'X' end as t1,
         id1,
         case when t2 like 'measurement%' then 'M' when t2 like 'observation%' then 'O'
              when t2 like 'specimen%' then 'S' when t2 like 'condition%' then 'C' else 'X' end as t2,
         id2
  from lnk0
),
lnk as (
  select t1, id1, t2, id2 from lnk1
  union
  select t2, id2, t1, id1 from lnk1
),
bcm as (
  select m.measurement_id, m.person_id, m.measurement_concept_id, m.value_as_concept_id
  from @cdm.measurement m
  join idx on idx.person_id = m.person_id
  where (m.measurement_concept_id in (select concept_id from bct)
         or exists (select 1 from lnk l
                    where l.t1 = 'M' and l.id1 = m.measurement_id and l.t2 = 'S'
                      and l.id2 in (select specimen_id from bsp)))
    and (m.visit_occurrence_id in (select visit_occurrence_id from ev)
         or (m.visit_occurrence_id is null and not (select mlink from lk)
             and m.measurement_date >= idx.index_date))
),
iso_m as (
  select 'M' || b.measurement_id as isolate_id, b.person_id,
         'M'::text as t, b.measurement_id::bigint as id
  from bcm b
  where b.value_as_concept_id in (select concept_id from org)
),
iso_o as (
  select 'O' || o.observation_id as isolate_id, o.person_id,
         'O'::text as t, o.observation_id::bigint as id
  from @cdm.observation o
  join idx on idx.person_id = o.person_id
  where (o.observation_concept_id in (select concept_id from org)
         or o.value_as_concept_id in (select concept_id from org))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and o.person_id not in (select person_id from iso_m)
    and (exists (select 1 from lnk l
                 where l.t1 = 'O' and l.id1 = o.observation_id and l.t2 = 'M'
                   and l.id2 in (select measurement_id from bcm))
         or ((o.observation_concept_id in (select concept_id from bct)
              or exists (select 1 from lnk l
                         where l.t1 = 'O' and l.id1 = o.observation_id and l.t2 = 'S'
                           and l.id2 in (select specimen_id from bsp)))
             and (o.visit_occurrence_id in (select visit_occurrence_id from ev)
                  or (o.visit_occurrence_id is null and not (select olink from lk)
                      and o.observation_date >= idx.index_date))))
),
iso_p as (
  select 'M' || b.measurement_id as isolate_id, b.person_id,
         'M'::text as t, b.measurement_id::bigint as id
  from bcm b
  where b.value_as_concept_id in (select concept_id from pos)
    and b.measurement_concept_id in (select concept_id from gct)
    and b.person_id not in (select person_id from iso_m)
    and b.person_id not in (select person_id from iso_o)
),
iso as (
  select * from iso_m
  union all
  select * from iso_o
  union all
  select * from iso_p
),
ph as (
  select c.concept_id,
         case
           when lower(c.concept_name) like 'ampicillin [susceptibility]%'
             or lower(c.concept_name) like 'penicillin [susceptibility]%'
             or lower(c.concept_name) like 'penicillin g [susceptibility]%'
             or lower(c.concept_name) like 'penicillin v [susceptibility]%' then 1
           when lower(c.concept_name) like 'oxacillin [susceptibility]%'
             or lower(c.concept_name) like 'methicillin [susceptibility]%' then 2
           when lower(c.concept_name) like 'vancomycin [susceptibility]%' then 3
           when lower(c.concept_name) like 'amoxicillin+clavulanate [susceptibility]%' then 4
           when lower(c.concept_name) like 'piperacillin+tazobactam [susceptibility]%' then 5
           when lower(c.concept_name) like 'ceftriaxone [susceptibility]%'
             or lower(c.concept_name) like 'cefotaxime [susceptibility]%' then 6
           when lower(c.concept_name) like 'cefepime [susceptibility]%' then 7
           when lower(c.concept_name) like 'ceftazidime [susceptibility]%' then 8
           when lower(c.concept_name) like 'ciprofloxacin [susceptibility]%' then 9
           when lower(c.concept_name) like 'meropenem [susceptibility]%' then 10
           when lower(c.concept_name) like 'ceftolozane+tazobactam [susceptibility]%' then 11
           when lower(c.concept_name) like 'ceftazidime+avibactam [susceptibility]%' then 12
         end as phenotype
  from @cdm.concept c
  where c.vocabulary_id = 'LOINC' and c.domain_id = 'Measurement'
    and lower(c.concept_name) like '%[susceptibility]%'
),
res as (
  select concept_id from @cdm.concept
  where concept_id in (4148441, 45878594, 4188539, 45877994, 9191, 45884084, 4181412, 45879438, 4126681, 45877985)
),
pr as (
  select 'M'::text as t, m.measurement_id::bigint as id, ph.phenotype
  from @cdm.measurement m
  join ph on ph.concept_id = m.measurement_concept_id
  where ph.phenotype is not null
    and (coalesce(m.value_as_concept_id, 0) = 0 or m.value_as_concept_id in (select concept_id from res))
  union all
  select 'O'::text, o.observation_id::bigint, ph.phenotype
  from @cdm.observation o
  join ph on ph.concept_id = o.observation_concept_id
  where ph.phenotype is not null
    and (coalesce(o.value_as_concept_id, 0) = 0 or o.value_as_concept_id in (select concept_id from res))
)
select distinct i.isolate_id, pr.phenotype
from iso i
join lnk l on l.t1 = i.t and l.id1 = i.id
join pr on pr.t = l.t2 and pr.id = l.id2
