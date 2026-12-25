with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4044878, 4181583, 257011, 4226263, 4283893, 372328)
  union
  select 4339468
)
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
