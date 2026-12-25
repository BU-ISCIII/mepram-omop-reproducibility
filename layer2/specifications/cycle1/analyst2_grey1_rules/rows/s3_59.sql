select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 1340218, 1340226, 1340222, 1340220)
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id in (8715, 4205408, 4214577))
