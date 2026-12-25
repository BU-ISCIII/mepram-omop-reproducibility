-- s3_73 Prosthetic cardiac valve (item 72 Yes): history row (H7: value 4145884, 'Maps to value' of Prosthetic heart valve in situ, under 4145119) with value in desc 4145119, 4102679, 4014682, 42538119, 4165384; No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4145119, 4102679, 4014682, 42538119, 4165384)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
