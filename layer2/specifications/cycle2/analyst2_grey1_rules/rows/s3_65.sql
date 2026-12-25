with v as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4155973, 4004517)
  union
  select 4322976
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340206
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hat)
  and o.value_as_concept_id in (select concept_id from v)
