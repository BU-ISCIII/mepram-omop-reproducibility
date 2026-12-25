with ed as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
pinf as (
  select co.condition_occurrence_id, co.person_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.visit_occurrence_id is null
),
porg as (
  select distinct fr.fact_id_2 as org_id, p.person_id, p.condition_start_date
  from @cdm.fact_relationship fr
  join pinf p on p.condition_occurrence_id = fr.fact_id_1
  where fr.domain_concept_id_1 = 19
    and fr.domain_concept_id_2 = 27
)
select distinct f.person_id
from @cdm.observation f
join porg
  on porg.org_id = f.observation_event_id
 and porg.person_id = f.person_id
join ed on ed.person_id = f.person_id
where f.observation_concept_id = 37017134
  and f.obs_event_field_concept_id = 1147165
  and f.value_as_concept_id = 9191
  and porg.condition_start_date < ed.index_date
