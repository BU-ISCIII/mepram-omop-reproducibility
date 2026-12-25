select c.person_id
from @cdm.observation c
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27 and fr.fact_id_1 = c.observation_id and fr.domain_concept_id_2 = 27
join @cdm.observation g on g.observation_id = fr.fact_id_2
where fr.relationship_concept_id in (44818768, 44818866)
  and c.visit_occurrence_id is null
  and coalesce(c.obs_event_field_concept_id, 0) not in (1147138, 1147729)
  and g.obs_event_field_concept_id in (1147138, 1147729)
  and g.observation_concept_id <> 4259632
