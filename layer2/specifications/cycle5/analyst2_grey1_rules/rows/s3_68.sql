with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
ps as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37204304, 40481840, 4287998, 4033677)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4145119, 4145884, 4160418, 4165384, 4298105, 4102679)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from ps)
