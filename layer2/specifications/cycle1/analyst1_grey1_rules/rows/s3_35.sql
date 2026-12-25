-- s3_35 Immunosuppression (item 29 Yes): history row (H2) with value in desc 4242843 Immunosuppression, desc 4153516 Patient immunocompromised, 433740 Immunodeficiency disorder (exact: its descendants include AIDS); No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4242843, 4153516)
  union
  select 433740
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
