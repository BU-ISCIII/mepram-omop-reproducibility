-- s3_71 ICU admission < last 12 months (item 62 Yes), revised: OBSERVATION 1340218 History of event within 1 year (exact, H2) with value 4138933 Admission to intensive care unit + desc (the admission concept is a value, never the attribute, as P7 states for items 60 and 61)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4138933)
