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
),
pinf as (
  select co.person_id, co.condition_occurrence_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.visit_occurrence_id is null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.condition_start_date < ix.index_date
)
select pinf.person_id
from pinf
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 19
 and fr.fact_id_1 = pinf.condition_occurrence_id
 and fr.relationship_concept_id = 44818768
 and fr.domain_concept_id_2 = 27
join @cdm.observation org
  on org.observation_id = fr.fact_id_2
 and org.person_id = pinf.person_id
 and org.obs_event_field_concept_id = 1147138
join @cdm.observation f
  on f.obs_event_field_concept_id = 1147165
 and f.observation_event_id = org.observation_id
where f.value_as_concept_id = 9191
