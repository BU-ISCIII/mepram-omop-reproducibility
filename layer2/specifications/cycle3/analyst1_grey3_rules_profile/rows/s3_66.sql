with ix as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
pinf as (
  select co.person_id, co.condition_occurrence_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.visit_occurrence_id is null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
),
lnk as (
  select fr.fact_id_1 as cond_id, fr.fact_id_2 as org_obs_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 19
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818768
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 19
    and fr.relationship_concept_id = 44818866
)
select distinct p.person_id
from pinf p
join ix on ix.person_id = p.person_id
join lnk l on l.cond_id = p.condition_occurrence_id
join @cdm.observation f
  on f.observation_event_id = l.org_obs_id
 and f.obs_event_field_concept_id = 1147165
where f.person_id = p.person_id
  and f.observation_concept_id = 37017134
  and f.value_as_concept_id = 9191
  and p.condition_start_date < ix.index_date
