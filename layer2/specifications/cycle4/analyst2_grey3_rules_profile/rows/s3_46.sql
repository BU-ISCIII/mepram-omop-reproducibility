select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id = 317510
  and not exists (select 1 from @cdm.observation n
                  where n.person_id = o.person_id
                    and n.observation_concept_id = 40481925
                    and n.value_as_concept_id = 317510)
