with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4028389, 255848, 4175297)
  union
  select 4170143
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4181583, 4044878, 4283893, 4226263, 4234533)
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
