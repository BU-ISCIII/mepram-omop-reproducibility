-- White box: sepsis and positive blood culture groups
with bc as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.measurement_concept_id in (select concept_id from @cdm.concept where vocabulary_id = 'LOINC'
    and concept_code in ('600-7', '601-5', '5883-4', '38401-6', '11475-1')) and m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225 and m.value_as_concept_id = 9191),
sep as (select distinct person_id from @cdm.condition_occurrence where condition_concept_id = 132797)
select p.person_id, v.visit_start_date as index_date,
       case when sep.person_id is null then 0 else 1 end as sepsis,
       case when bc.person_id is null then 0 else 1 end as bc_positive
from @cdm.person p
join @cdm.visit_occurrence v on v.person_id = p.person_id
left join sep on sep.person_id = p.person_id
left join bc on bc.person_id = p.person_id
