select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 1340216, 1340217, 1340218, 1340220, 1340221, 1340222,
                                   1340223, 1340226)
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id = 4138933)
