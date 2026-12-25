with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4178904, 37162916, 4260205)
    and (ca.descendant_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                      where ancestor_concept_id = 4260205)
         or ca.descendant_concept_id not in (select descendant_concept_id from @cdm.concept_ancestor
                                             where ancestor_concept_id = 437663))
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.visit_occurrence_id is not null
  and co.condition_status_concept_id is null
  and co.condition_source_value is not null
