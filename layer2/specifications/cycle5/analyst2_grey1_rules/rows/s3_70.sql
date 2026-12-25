with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
sg as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4301351
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4027403, 40481840, 4146536, 4179713, 4004517, 4155973, 4188466, 4003037, 4287375, 4145119)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from sg)
