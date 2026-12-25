with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4028062, 196152)
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id in (3655135, 195856, 192956, 198809,
                                        81902, 4220328, 4311853, 195588, 198199,
                                        4193988, 4129391, 199067, 4021397, 4075295,
                                        4291005))
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
