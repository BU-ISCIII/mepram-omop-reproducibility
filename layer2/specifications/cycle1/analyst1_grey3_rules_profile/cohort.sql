-- cohort.sql (revised): all persons (G1), index date = start of the ED visit (P2), sepsis = item 46 Yes = CONDITION_OCCURRENCE of 132797 Sepsis + desc minus 196236 Septic shock + desc (S2, H1), bc_positive = at least one culture MEASUREMENT linked by meas_event_field_concept_id 1147049 to a SPECIMEN of 4001225 Blood specimen + desc with value 9191 Positive (item 95 Yes, M1, M6), whatever its test concept or date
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
sepsis_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 196236
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sepsis_cs)
),
blood_spec as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
bc_p as (
  select distinct m.person_id
  from @cdm.measurement m
  join blood_spec b on b.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc_p b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
