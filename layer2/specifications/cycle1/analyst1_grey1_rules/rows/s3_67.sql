-- s3_67 Urinary catheter (item 69 Yes): history row (H7: value 36715149, 'Maps to value' of Urinary catheter in situ) with value in desc 4070667, 4035421, 4145656, 36715149, 4257824; No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4070667, 4035421, 4145656, 36715149, 4257824)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
