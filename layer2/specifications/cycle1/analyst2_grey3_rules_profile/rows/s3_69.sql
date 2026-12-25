select distinct c.person_id
from @cdm.observation c
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27
 and fr.fact_id_1 = c.observation_id
 and fr.domain_concept_id_2 = 27
 and fr.relationship_concept_id = 44818768
join @cdm.observation o
  on o.observation_id = fr.fact_id_2
 and o.person_id = c.person_id
where c.visit_occurrence_id is null
  and c.observation_concept_id in (select ca.descendant_concept_id
                                   from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 4280828)
  and o.observation_concept_id <> 4259632
