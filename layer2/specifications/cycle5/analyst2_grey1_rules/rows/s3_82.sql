with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4028062, 196152)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3655135, 195856, 192956, 4098128, 81902, 4193988, 4075295, 4021397, 4302765, 4062133, 199067, 4200518)
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
