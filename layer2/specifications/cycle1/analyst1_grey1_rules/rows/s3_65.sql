-- s3_65 Ambulatory invasive procedures < last month (item 65 Yes): history row (H2, any window) with value in desc 4155973 Outpatient procedure, desc 4004517 Ambulatory surgery or 4322976 Procedure (exact; 'Maps to' of 40573496 Invasive procedure, V1); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4155973, 4004517)
  union
  select 4322976
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
