select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id in (4181583, 4044878, 4226263, 4283893, 372328))
