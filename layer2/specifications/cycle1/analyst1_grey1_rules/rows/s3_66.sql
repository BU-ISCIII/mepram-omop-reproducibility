-- s3_66 MDRO infection < last 12 months (item 79 Yes, item 74 before the index date): previous-infection CONDITION_OCCURRENCE (visit NULL, L1) dated before the index date, FACT_RELATIONSHIP domain 19 -> 27 to its organism OBSERVATION (L1), MDRO OBSERVATION on that organism (obs_event_field_concept_id 1147165) with 9191 Yes (M3); syndrome not required (rows.csv)
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = co.condition_occurrence_id and fr.domain_concept_id_2 = 27
join @cdm.observation f
  on f.obs_event_field_concept_id = 1147165 and f.observation_event_id = fr.fact_id_2
where co.visit_occurrence_id is null
  and co.condition_start_date < i.index_date
  and f.value_as_concept_id = 9191
