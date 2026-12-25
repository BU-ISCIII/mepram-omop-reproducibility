select org.person_id
from @cdm.observation org
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27
 and fr.domain_concept_id_2 = 27
 and ((fr.relationship_concept_id = 44818768 and fr.fact_id_2 = org.observation_id)
   or (fr.relationship_concept_id = 44818866 and fr.fact_id_1 = org.observation_id))
where org.obs_event_field_concept_id = 1147138
  and org.visit_occurrence_id is null
  and coalesce(org.observation_concept_id, 0) <> 4259632
