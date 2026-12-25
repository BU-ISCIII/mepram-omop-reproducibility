select distinct g.person_id
from @cdm.fact_relationship fr
join @cdm.observation g on g.observation_id = fr.fact_id_2
where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
  and fr.relationship_concept_id in (44818768, 44818866)
  and g.obs_event_field_concept_id = 1147138
  and g.observation_concept_id <> 4259632
