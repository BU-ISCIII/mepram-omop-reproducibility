with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4028062, 196152, 4195847)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3655135, 195856, 192956, 81902, 4311853, 4129391, 4193988, 4200518,
                                199067, 4075295, 194984)
)
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
