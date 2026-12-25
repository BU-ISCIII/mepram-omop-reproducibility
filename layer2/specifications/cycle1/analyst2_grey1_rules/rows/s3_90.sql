select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id in (4129391, 4193988, 4060296, 199067,
                                                                4102318, 4200518, 4302765, 4021397))
