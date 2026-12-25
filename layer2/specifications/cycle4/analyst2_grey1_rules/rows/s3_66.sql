with idx as (
  select p.person_id, coalesce(v.d, op.d + 365) as index_date
  from @cdm.person p
  left join (select person_id, min(visit_start_date) as d from @cdm.visit_occurrence
             where visit_concept_id = 9203 group by person_id) v on v.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
fr as (
  select f.fact_id_1 as cond_id, f.fact_id_2 as org_id
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 19 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id = 44818768
  union
  select f.fact_id_2, f.fact_id_1
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 19
    and f.relationship_concept_id = 44818866
)
select distinct co.person_id
from fr
join @cdm.condition_occurrence co on co.condition_occurrence_id = fr.cond_id
join idx i on i.person_id = co.person_id
join @cdm.observation m on m.observation_event_id = fr.org_id
where co.visit_occurrence_id is null
  and co.condition_start_date < i.index_date
  and m.obs_event_field_concept_id = 1147165
  and m.value_as_concept_id = 9191
