with ev as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ev e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
epv as (
  select v.person_id, v.visit_occurrence_id
  from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id
  where v.visit_start_date >= i.index_date
     or v.visit_occurrence_id in (select e.visit_occurrence_id from ev e)
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
    and ca.descendant_concept_id not in (select x.descendant_concept_id from @cdm.concept_ancestor x where x.ancestor_concept_id = 196236)
    and ca.descendant_concept_id not in (196236, 763164, 763165, 1076394, 37395591)
  union
  select 132797
),
sepsis_p as (
  select c.person_id
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from sep)
         or (o.observation_concept_id in (3027027, 4234469, 46234711, 4160001, 46234706)
             and o.value_as_concept_id in (select concept_id from sep)))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632
),
pos as (
  select unnest(array[9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438]) as concept_id
),
bspec as (
  select s.specimen_id::bigint as specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
     or s.specimen_concept_id = 4001225
),
mspec as (
  select fr.fact_id_1::bigint as measurement_id, fr.fact_id_2::bigint as specimen_id
  from @cdm.fact_relationship fr where fr.domain_concept_id_1 = 21 and fr.domain_concept_id_2 = 36
  union
  select fr.fact_id_2::bigint, fr.fact_id_1::bigint
  from @cdm.fact_relationship fr where fr.domain_concept_id_1 = 36 and fr.domain_concept_id_2 = 21
  union
  select m.measurement_id::bigint, m.measurement_event_id::bigint
  from @cdm.measurement m
  where m.measurement_event_id is not null
    and m.meas_event_field_concept_id in (select c.concept_id from @cdm.concept c
                                          where c.vocabulary_id = 'CDM' and c.concept_name = 'specimen.specimen_id')
),
bct as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4107893
  union
  select unnest(array[4107893, 3023368, 3005745, 3006673, 3009171, 1469621, 1470017, 3004730, 3007827, 3017348,
                      3017879, 3024543, 3027095, 3027759, 3049876, 3053320, 1175306, 1175374, 1176227])
),
gct as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4189544, 4016945)
  union
  select unnest(array[3002619, 3024461, 3013867, 3011298, 3000494, 3042936, 3036944, 3000372, 3045560, 3045058,
                      3046647, 3043578, 3044420, 3046136, 3043867, 3013607, 3011033, 3014948, 21491103])
),
bc_p as (
  select m.person_id
  from @cdm.measurement m join idx i on i.person_id = m.person_id
  where (m.value_as_concept_id in (select concept_id from org) or m.value_as_concept_id in (select concept_id from pos))
    and (m.measurement_concept_id in (select concept_id from bct)
         or (m.measurement_concept_id in (select concept_id from gct)
             and exists (select 1 from mspec ms join bspec b on b.specimen_id = ms.specimen_id
                         where ms.measurement_id = m.measurement_id)))
    and (m.visit_occurrence_id in (select e.visit_occurrence_id from epv e where e.person_id = m.person_id)
         or (m.visit_occurrence_id is null and m.measurement_date >= i.index_date - 1))
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc_p b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
