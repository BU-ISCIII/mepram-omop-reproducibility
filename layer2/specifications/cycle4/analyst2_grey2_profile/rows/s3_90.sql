with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4129391, 4193988, 4200518, 199067, 4075295)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 81902
)
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
