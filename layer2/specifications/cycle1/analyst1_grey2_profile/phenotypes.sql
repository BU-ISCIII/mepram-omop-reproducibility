-- phenotypes.sql: resistance phenotypes (item 99) of the isolates of isolates.sql (same isolate logic and isolate_id: 3009171 added, MDRO concepts out of the organism set); susceptibility records linked to the isolate (G10)
with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
),
dom(dom_id, tbl) as (
  values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'),
         (10, 'procedure_occurrence'), (13, 'drug_exposure'), (17, 'device_exposure'),
         (8, 'visit_occurrence'), (32527, 'episode')
),
lnk as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         lower(split_part(fc.concept_name, '.', 1)) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join @cdm.concept fc on fc.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation'::text, o.observation_id::bigint,
         lower(split_part(fc.concept_name, '.', 1)), o.observation_event_id::bigint
  from @cdm.observation o
  join @cdm.concept fc on fc.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.tbl::text, fr.fact_id_1::bigint, d2.tbl::text, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.dom_id = fr.domain_concept_id_1
  join dom d2 on d2.dom_id = fr.domain_concept_id_2
),
lnk2 as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
),
blood_spec as (
  select s.specimen_id::bigint as specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
culture as (
  select m.measurement_id::bigint as measurement_id, m.person_id, m.measurement_date,
         m.visit_occurrence_id, m.value_as_concept_id
  from @cdm.measurement m
  where m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (4107893, 3023368, 3005745, 3006673, 3009171))
     or (m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (3002619, 3024461, 3013867, 3042936, 4189544, 4016945))
         and exists (
          select 1 from lnk2 l
          join blood_spec b on b.specimen_id = l.id2
          where l.t1 = 'measurement' and l.id1 = m.measurement_id and l.t2 = 'specimen'))
),
ep_culture as (
  select c.measurement_id, c.person_id, c.value_as_concept_id
  from culture c
  join idx i on i.person_id = c.person_id
  left join @cdm.visit_occurrence v on v.visit_occurrence_id = c.visit_occurrence_id
  where coalesce(v.visit_start_date, c.measurement_date) >= i.index_date
),
org_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, m.value_as_concept_id as organism_concept_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.value_as_concept_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.observation_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
),
iso as (
  select 'm' || c.measurement_id::text as isolate_id, c.person_id,
         c.value_as_concept_id as organism_concept_id,
         c.measurement_id as mid, 'measurement'::text as ot, c.measurement_id as oid
  from ep_culture c
  where c.value_as_concept_id in (select concept_id from org)
  union all
  select 'm' || c.measurement_id::text || '-' || r.t || r.id::text, c.person_id,
         r.organism_concept_id, c.measurement_id, r.t, r.id
  from ep_culture c
  join lnk2 l on l.t1 = 'measurement' and l.id1 = c.measurement_id
  join org_rec r on r.t = l.t2 and r.id = l.id2
  where c.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438, 45877737)
    and not (r.t = 'measurement' and r.id in (
          select e.measurement_id from ep_culture e
          where e.value_as_concept_id in (select concept_id from org)))
  union all
  select 'm' || c.measurement_id::text, c.person_id, null::integer,
         c.measurement_id, 'measurement'::text, c.measurement_id
  from ep_culture c
  where c.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438, 45877737)
    and not exists (
          select 1 from lnk2 l
          join org_rec r on r.t = l.t2 and r.id = l.id2
          where l.t1 = 'measurement' and l.id1 = c.measurement_id)
),
iso1 as (
  select distinct on (isolate_id) isolate_id, person_id, organism_concept_id, mid, ot, oid
  from iso
  order by isolate_id, organism_concept_id
),
phen(k, anc) as (
  values (1, 37042456), (1, 37074113), (1, 37052798), (2, 37025855), (2, 37060998), (3, 37042923),
         (4, 37038447), (5, 37055082), (6, 37050543), (6, 37030670), (7, 37022081), (8, 37061061),
         (9, 37048138), (10, 37070099), (11, 37071989), (12, 37075895)
),
phen_cs as (
  select p.k, ca.descendant_concept_id as concept_id
  from phen p
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = p.anc
),
res_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, pc.k
  from @cdm.measurement m
  join phen_cs pc on pc.concept_id = m.measurement_concept_id
  where coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_concept_id, 0) not in (4038110, 36210475, 4043352)
  union all
  select 'observation'::text, o.observation_id::bigint, pc.k
  from @cdm.observation o
  join phen_cs pc on pc.concept_id = o.observation_concept_id
  where coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_concept_id, 0) not in (4038110, 36210475, 4043352)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
)
select distinct i.isolate_id, r.k as phenotype
from iso1 i
join lnk2 l on (l.t1 = 'measurement' and l.id1 = i.mid) or (l.t1 = i.ot and l.id1 = i.oid)
join res_rec r on r.t = l.t2 and r.id = l.id2
