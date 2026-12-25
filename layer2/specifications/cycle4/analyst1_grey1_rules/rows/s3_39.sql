with v as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4186898, 255573, 255841, 256449, 317009, 314971, 4179670, 259044)
  union select 4063381
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select c from v)
