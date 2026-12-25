select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id in (3661548, 435371))
  and co.visit_occurrence_id is not null
  and co.condition_status_concept_id is null
  and co.condition_source_value is not null
