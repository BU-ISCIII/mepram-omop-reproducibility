with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4193182, 4075295, 4021397, 4302765, 4062133, 199067, 4200518)
  union
  select 4193988
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
