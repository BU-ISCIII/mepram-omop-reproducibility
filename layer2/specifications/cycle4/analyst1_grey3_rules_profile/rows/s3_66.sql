with
ix as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
)
select distinct co.person_id
from @cdm.condition_occurrence co
join ix on ix.person_id = co.person_id
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = co.condition_occurrence_id
 and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768
join @cdm.observation x
  on x.observation_event_id = fr.fact_id_2 and x.obs_event_field_concept_id = 1147165
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and co.condition_start_date < ix.index_date
  and x.observation_concept_id = 37017134
  and x.value_as_concept_id = 9191
