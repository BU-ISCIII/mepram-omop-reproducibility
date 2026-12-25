-- s3_62 Hospital admission < last month (item 61 Yes), revised: OBSERVATION 1340216 History of event within 1 month (exact) with value 8715 Hospital admission + desc (H2, P7: the row is dated on the index date, so no date test)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340216
  and o.value_as_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 8715)
