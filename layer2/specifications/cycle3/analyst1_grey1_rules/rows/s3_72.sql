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
col as (
  select org.person_id, org.observation_date
  from @cdm.observation org
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 27
   and fr.domain_concept_id_2 = 27
   and ((fr.relationship_concept_id = 44818768 and fr.fact_id_2 = org.observation_id)
     or (fr.relationship_concept_id = 44818866 and fr.fact_id_1 = org.observation_id))
  where org.obs_event_field_concept_id = 1147138
    and org.visit_occurrence_id is null
)
select col.person_id
from col
join ix on ix.person_id = col.person_id
where col.observation_date between ix.index_date - 365 and ix.index_date
