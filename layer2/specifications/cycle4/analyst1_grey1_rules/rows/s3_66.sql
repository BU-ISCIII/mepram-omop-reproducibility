select distinct co.person_id
from @cdm.condition_occurrence co
join @cdm.visit_occurrence v on v.person_id = co.person_id and v.visit_concept_id = 9203
join @cdm.fact_relationship fr on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = co.condition_occurrence_id
                              and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768
join @cdm.observation f on f.observation_event_id = fr.fact_id_2 and f.obs_event_field_concept_id = 1147165
where co.visit_occurrence_id is null
  and co.condition_start_date < v.visit_start_date
  and f.value_as_concept_id = 9191
