with cs as (
  (select descendant_concept_id as concept_id from @cdm.concept_ancestor
   where ancestor_concept_id = 443392
   union
   select 438112)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4189640, 4185782, 432571, 37151896, 317510, 437233, 4175485,
                                4079147, 4186240)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from cs)
  and not exists (select 1 from @cdm.observation n
                  where n.person_id = o.person_id
                    and n.observation_concept_id = 40481925
                    and n.value_as_concept_id in (select concept_id from cs))
