-- s3_63 Venous catheter (item 68 Yes): history row (H7: 1340204 with the 'Maps to value' of Intravenous/Central venous catheter in situ, 4214115/4052413) with value in desc 4124377, 4179206, 4214115, 4052413, 4322380; No-row persons (4166732) removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4124377, 4179206, 4214115, 4052413, 4322380)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
