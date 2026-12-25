-- s3_59 Hospital admission < last 12 months (item 60 Yes), revised: OBSERVATION 1340218 History of event within 1 year (exact, because its descendant 1340216 is item 61) with value 8715 Hospital admission + desc (H2, P7)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 8715)
