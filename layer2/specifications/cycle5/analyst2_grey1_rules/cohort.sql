with vis as (
  select distinct on (v.person_id) v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  order by v.person_id, case when v.visit_concept_id = 9203 then 0 else 1 end, v.visit_start_date, v.visit_occurrence_id
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 196236
),
sepsis as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.visit_occurrence_id is not null
),
bc as (
  select m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select p.person_id,
  vis.visit_start_date::date as index_date,
  case when p.person_id in (select person_id from sepsis) then 1 else 0 end as sepsis,
  case when p.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from @cdm.person p
left join vis on vis.person_id = p.person_id
