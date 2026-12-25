with ed as (
  select person_id, min(visit_start_date) as index_date
  from @cdm.visit_occurrence
  where visit_concept_id = 9203
  group by person_id
)
select distinct co.person_id
from @cdm.condition_occurrence co
join ed on ed.person_id = co.person_id
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 19
 and fr.fact_id_1 = co.condition_occurrence_id
 and fr.domain_concept_id_2 = 27
 and fr.relationship_concept_id = 44818768
join @cdm.observation f
  on f.obs_event_field_concept_id = 1147165
 and f.observation_event_id = fr.fact_id_2
where co.visit_occurrence_id is null
  and co.condition_start_date < ed.index_date
  and f.value_as_concept_id = 9191
