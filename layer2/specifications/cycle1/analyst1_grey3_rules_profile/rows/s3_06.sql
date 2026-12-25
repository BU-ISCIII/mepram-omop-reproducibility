-- s3_06 Over 65 (item 8 Yes), revised: OBSERVATION of 4010349 Age more than 65 years + desc (P1: item 8 Yes is an age-finding observation, identical to age 66 or more in completed years)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4010349)
