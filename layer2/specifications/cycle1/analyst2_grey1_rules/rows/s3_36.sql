select o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id = 443392
                                union
                                select 438112
                                except
                                select descendant_concept_id from @cdm.concept_ancestor
                                where ancestor_concept_id in (4147164, 432571, 317510, 4003834))
