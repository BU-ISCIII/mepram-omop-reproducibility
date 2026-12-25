with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
pinf as (
  select c.person_id, c.condition_start_date, fr.fact_id_2 as org_id
  from @cdm.fact_relationship fr
  join @cdm.condition_occurrence c on c.condition_occurrence_id = fr.fact_id_1
  where fr.domain_concept_id_1 = 19
    and fr.domain_concept_id_2 = 27
  union
  select c.person_id, c.condition_start_date, fr.fact_id_1
  from @cdm.fact_relationship fr
  join @cdm.condition_occurrence c on c.condition_occurrence_id = fr.fact_id_2
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 19
)
select distinct f.person_id
from pinf f
join @cdm.observation m
  on m.observation_event_id = f.org_id
 and m.person_id = f.person_id
join idx i on i.person_id = f.person_id
where m.obs_event_field_concept_id = 1147165
  and m.value_as_concept_id = 9191
  and f.condition_start_date < i.index_date
