with ed as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
sepsis as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id = 132797
),
bc as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select p.person_id,
       ed.index_date,
       case when p.person_id in (select person_id from sepsis) then 1 else 0 end as sepsis,
       case when p.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from @cdm.person p
left join ed on ed.person_id = p.person_id
