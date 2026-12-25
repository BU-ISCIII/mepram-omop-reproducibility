select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (4028265, 4119460, 441589)
    except
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (4258835, 4181811, 4149606, 42537216, 1077006))
