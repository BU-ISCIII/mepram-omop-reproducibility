-- s3_59 Hospital admission < last 12 months (item 60 Yes): history row (P7, H2) with value in desc 8715 Hospital admission or desc 4205408 Inpatient stay and a history concept in desc 1340204 minus desc 1340216 (windows of 1 month or less = item 61); persons with an admission No row removed (H3: the item 61 No row is loaded only when item 60 is not Yes)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (8715, 4205408)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
