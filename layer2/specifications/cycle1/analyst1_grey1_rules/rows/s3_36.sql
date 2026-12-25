-- s3_36 Solid neoplasm (item 20 = 2 or 3): history row (H2/H4) with value in desc 443392 Malignant neoplastic disease (the item-20 concept negates malignant neoplasms in general, H3) minus haematological sets (4189640, 4147164, 4212328, 4173971, 432571, 317510; items 22, 23); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 443392
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4189640, 4147164, 4212328, 4173971, 432571, 317510)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
