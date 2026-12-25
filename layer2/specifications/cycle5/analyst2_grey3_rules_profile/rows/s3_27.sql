select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 437390)
