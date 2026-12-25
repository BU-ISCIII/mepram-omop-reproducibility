select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (443392, 432851)
