with idx as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
inf as (
  select co.person_id, co.condition_start_date, fr.fact_id_2 as org_id
  from @cdm.condition_occurrence co
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 19
   and fr.fact_id_1 = co.condition_occurrence_id
   and fr.domain_concept_id_2 = 27
   and fr.relationship_concept_id = 44818768
  where co.visit_occurrence_id is null
  union
  select co.person_id, co.condition_start_date, fr.fact_id_1
  from @cdm.condition_occurrence co
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_2 = 19
   and fr.fact_id_2 = co.condition_occurrence_id
   and fr.domain_concept_id_1 = 27
   and fr.relationship_concept_id = 44818866
  where co.visit_occurrence_id is null
)
select distinct f.person_id
from inf f
join idx i on i.person_id = f.person_id
join @cdm.observation fl
  on fl.observation_event_id = f.org_id
 and fl.obs_event_field_concept_id = 1147165
 and fl.person_id = f.person_id
where fl.value_as_concept_id = 9191
  and f.condition_start_date < i.index_date
