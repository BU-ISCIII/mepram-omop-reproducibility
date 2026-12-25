select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (4258835, 4181811, 4149606, 42537216, 1077006)
    except
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (81902, 4311853, 198199, 195588, 4028070, 435785, 4028062, 196152))
