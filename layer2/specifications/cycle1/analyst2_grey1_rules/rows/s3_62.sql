select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340216, 1340217, 1340221, 1340223)
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id in (8715, 4205408, 4214577))
