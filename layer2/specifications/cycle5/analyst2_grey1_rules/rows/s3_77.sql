with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4188466, 4287375, 4003037, 4107114)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id = 0
  and o.observation_source_concept_id = 3586481
