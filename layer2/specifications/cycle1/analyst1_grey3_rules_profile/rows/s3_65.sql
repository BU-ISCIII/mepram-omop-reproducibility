-- s3_65 Ambulatory invasive procedures < last month (item 65 Yes), revised: OBSERVATION 1340216 History of event within 1 month (exact, H2) with value 4004517 Ambulatory surgery + desc
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340216
  and o.value_as_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4004517)
