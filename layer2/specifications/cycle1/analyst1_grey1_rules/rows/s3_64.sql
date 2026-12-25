-- s3_64 Other indwelling devices (item 73 Yes): history row (H7) with value 37204303 Insertion procedure, the 'Maps to value' of 4265443 Device in situ (exact: its descendants are the specific device rows); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs(concept_id) as (
  values (37204303)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
