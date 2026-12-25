with ed as (
  select distinct on (v.person_id) v.person_id, v.visit_occurrence_id, v.visit_start_date as index_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
)
select co.person_id
from @cdm.condition_occurrence co
join ed on ed.person_id = co.person_id
where co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135,
                                                                4029043, 4181811, 4193176, 4028265, 4193988, 4028070,
                                                                4327875, 4328373))
  and co.visit_occurrence_id is distinct from ed.visit_occurrence_id
  and co.condition_status_concept_id is distinct from 32890
