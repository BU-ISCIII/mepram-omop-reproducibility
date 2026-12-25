-- cohort.sql (rev 3): all persons (G1); index_date = start of the single ED visit 9203 (P2); sepsis (item 46) = CONDITION_OCCURRENCE with the ED visit and no condition status (S1, S2, P5) in desc 132797 Sepsis + 4029281 Sepsis syndrome (exact) minus desc 196236 Septic shock; bc_positive (item 95) = culture MEASUREMENT linked (1147049) to a 4001225 Blood specimen (M6) with value 9191 Positive (M1), whatever its date
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
sepsis_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  union
  select 4029281
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 196236
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sepsis_cs)
    and co.visit_occurrence_id is not null
    and co.condition_status_concept_id is null
),
bc_p as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select p.person_id,
       i.index_date,
       case when p.person_id in (select person_id from sepsis_p) then 1 else 0 end as sepsis,
       case when p.person_id in (select person_id from bc_p) then 1 else 0 end as bc_positive
from @cdm.person p
left join idx i on i.person_id = p.person_id
