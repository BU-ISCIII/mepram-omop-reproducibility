-- White box: MDRO infection < last 12 months
with idx as (select v.person_id, v.visit_start_date as index_date from @cdm.visit_occurrence v)
select c.person_id
from @cdm.condition_occurrence c
join idx on idx.person_id = c.person_id
join @cdm.fact_relationship fr on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = c.condition_occurrence_id
  and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768
join @cdm.observation m on m.observation_event_id = fr.fact_id_2 and m.obs_event_field_concept_id = 1147165
  and m.observation_concept_id = 37017134 and m.value_as_concept_id = 9191
where c.condition_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373) and c.condition_status_concept_id is null
  and c.condition_start_date < idx.index_date
