select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id = 194984)
  and not exists (select 1 from @cdm.observation n
                  where n.person_id = o.person_id
                    and n.observation_concept_id = 40481925
                    and n.value_as_concept_id = 194984)
