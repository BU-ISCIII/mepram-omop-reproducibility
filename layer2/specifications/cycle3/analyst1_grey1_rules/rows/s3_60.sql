with ix as (
  select p.person_id,
         coalesce(v.index_date, op.op_start + 365) as index_date
  from @cdm.person p
  left join (
    select vo.person_id, min(vo.visit_start_date) as index_date
    from @cdm.visit_occurrence vo
    where vo.visit_concept_id = 9203
    group by vo.person_id
  ) v on v.person_id = p.person_id
  left join (
    select op1.person_id, min(op1.observation_period_start_date) as op_start
    from @cdm.observation_period op1
    group by op1.person_id
  ) op on op.person_id = p.person_id
)
select de.person_id
from @cdm.drug_exposure de
join ix on ix.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= ix.index_date + 365
