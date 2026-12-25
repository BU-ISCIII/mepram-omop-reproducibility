-- s3_48 Peptic ulcer (item 16 Yes): history row (H2) with value in desc 4027663 Peptic ulcer; No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4027663)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
