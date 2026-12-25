select o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id in (255334, 253549, 4134867, 4134537)
                                except
                                select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id in (438112, 432250))
