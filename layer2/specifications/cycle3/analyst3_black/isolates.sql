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
         b.value_as_concept_id as organism_concept_id, b.measurement_concept_id as test_id,
         'M'::text as t, b.measurement_id::bigint as id
  from bcm b
  where b.value_as_concept_id in (select concept_id from org)
),
iso_o as (
  select 'O' || o.observation_id as isolate_id, o.person_id,
         case when o.observation_concept_id in (select concept_id from org)
              then o.observation_concept_id else o.value_as_concept_id end as organism_concept_id,
         o.observation_concept_id as test_id, 'O'::text as t, o.observation_id::bigint as id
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
  select 'M' || b.measurement_id as isolate_id, b.person_id, null::integer as organism_concept_id,
         b.measurement_concept_id as test_id, 'M'::text as t, b.measurement_id::bigint as id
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
mcs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (45770553, 37017134, 37016308, 37017452)
  union
  select concept_id from @cdm.concept where concept_id in (36307673, 1621092, 1988251, 21491103)
),
mdr_org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (45770553, 37017134)
),
mrow as (
  select 'O'::text as t, o.observation_id::bigint as id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from mcs)
     or (o.observation_concept_id in (select concept_id from mcs)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
         and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none'))
  union all
  select 'M'::text, m.measurement_id::bigint
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from mcs)
     or (m.measurement_concept_id in (select concept_id from mcs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and not (coalesce(m.value_as_concept_id, 0) = 0 and coalesce(m.value_as_number, 1) = 0))
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case
         when i.organism_concept_id = 4011683 then 'Escherichia coli'
         when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
         when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
         when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
         when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
         when i.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case
         when i.organism_concept_id in (select concept_id from mdr_org)
           or i.test_id in (select concept_id from mcs)
           or exists (select 1 from lnk l
                      join mrow r on r.t = l.t2 and r.id = l.id2
                      where l.t1 = i.t and l.id1 = i.id)
         then 1 else 0
       end as mdro
from iso i
