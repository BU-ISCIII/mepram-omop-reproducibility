/* Cohort: all persons; index = earliest ED visit; sepsis = item 46; bc_positive = item 95, a blood-culture MEASUREMENT (bctest) with a positive value recorded in the ED episode. Revised: the instance records item 95 as the value of the blood-culture test (achilles 1822: 3023368 = 9191 Positive 1964 / 9189 Negative 2036; ext02: only 3023368 and 3009171 point to the blood specimen, and every blood organism points to a valued culture), so the isolate-graph branch of spec_start is no longer needed (G2, G3 revised, G6, G10; E7, E9) */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
pos as (select unnest(array[9191, 45884084, 4126681, 4188539, 45877994, 4181412]) as concept_id),
bctest as (
  select unnest(array[3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730, 3007827,
                      3006673, 3027759, 3024543, 3009171, 1470017, 1469621]) as concept_id
),
bcpos as (
  select m.person_id
  from @cdm.measurement m
  join idx on idx.person_id = m.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = m.visit_occurrence_id
  where m.measurement_concept_id in (select concept_id from bctest)
    and m.value_as_concept_id in (select concept_id from pos)
    and (vo.visit_start_date >= idx.index_date
         or (m.visit_occurrence_id is null and m.measurement_date >= idx.index_date
             and not exists (select 1 from @cdm.measurement m2
                             where m2.person_id = m.person_id and m2.visit_occurrence_id is not null)))
),
seps as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 132797
  union select 132797
),
sepsis_p as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from seps)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from seps)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none')
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcpos b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
