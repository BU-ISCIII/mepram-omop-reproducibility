with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (201093, 4320030, 435613, 4299470)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4181811, 42537216, 1077006, 72410, 4180167, 4178815, 43021259, 4193988, 4075295, 4021397,
                                4302765, 4062133, 199067, 4200518)
  except
  select x from (values (4258835), (43021283), (4193176)) v(x)
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
