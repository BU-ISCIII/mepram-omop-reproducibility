-- s3_74 Permanent haemodialysis (item 66 Yes): history row (H2; History of hemodialysis maps to 1340204 + 4120120) with value in desc 4120120, 46273700, 40480136 or 4019967 (exact: its descendants include peritoneal dialysis); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4120120, 46273700, 40480136)
  union
  select 4019967
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
