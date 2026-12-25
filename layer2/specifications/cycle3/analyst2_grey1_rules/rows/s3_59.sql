with hs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (8715, 4205408, 9201, 3019044)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4138933, 32037)
),
wa as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340218
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
  union
  select 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from wa)
  and o.value_as_concept_id in (select concept_id from hs)
