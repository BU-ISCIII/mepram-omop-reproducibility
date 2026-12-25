with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193176, 72410, 4262590, 141663)
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id in (4320030, 201093, 4029043, 435613,
                                        4193988, 4129391, 199067, 4021397, 4075295,
                                        4258835, 4149606, 42537043))
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
