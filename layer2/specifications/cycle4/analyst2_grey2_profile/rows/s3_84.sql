with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (201093, 4320030, 435613, 4029043, 443600)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262,
                                72410, 4262590, 141663, 80482, 4193176)
)
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
