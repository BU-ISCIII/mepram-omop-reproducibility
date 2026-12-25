-- s3_45 Lymphoma (item 22 Yes): history row (H2) with value in desc 432571 Malignant lymphoma; persons with the item-22 No row removed (H3), which also drops lymphoma codes of item 21 when item 22 = No
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (432571)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
