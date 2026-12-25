select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (436222, 4162499)
