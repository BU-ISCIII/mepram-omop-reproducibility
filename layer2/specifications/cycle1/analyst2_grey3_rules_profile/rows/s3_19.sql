select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select ca.descendant_concept_id
                                  from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 4316083)
