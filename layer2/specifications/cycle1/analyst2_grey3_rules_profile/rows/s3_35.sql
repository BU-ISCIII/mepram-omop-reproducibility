select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select ca.descendant_concept_id
                                from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id = 4242843)
