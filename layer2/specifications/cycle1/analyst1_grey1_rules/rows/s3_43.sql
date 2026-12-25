-- s3_43 Liver disease (item 25 = 1 or 2; item 26 type): history row (H2/H4) with value in desc 194984 Disease of liver minus desc 438112 Neoplastic disease (liver cancers of item 21 descend from 194984); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 194984
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 438112
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
