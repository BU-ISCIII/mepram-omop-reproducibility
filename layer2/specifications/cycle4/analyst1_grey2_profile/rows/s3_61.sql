with
ix as (
  select p.person_id, v.visit_occurrence_id as ed_visit_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262)
                    or vo.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
                  then 0 else 1 end, vo.visit_start_date, vo.visit_occurrence_id
    limit 1) v on true
  left join (select person_id, min(observation_period_start_date) as op_start from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
pinf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373)
)
select distinct co.person_id
from @cdm.condition_occurrence co join ix on ix.person_id = co.person_id
where (co.condition_concept_id in (select concept_id from pinf) or co.condition_source_concept_id in (select concept_id from pinf))
  and (co.visit_occurrence_id is null or co.visit_occurrence_id is distinct from ix.ed_visit_id)
  and co.condition_status_concept_id is distinct from 32890
