/* s3_66 MDRO infection in the last 12 months (items 74, 79), revised: a previous-infection CONDITION_OCCURRENCE
   (visit_occurrence_id and condition_status_concept_id NULL, L1, P5) dated strictly before the index date (rows.csv),
   whose FACT_RELATIONSHIP 44818768 Has causative agent (domain 19 to 27, L1) points to its organism observation, which
   carries an MDRO flag OBSERVATION 37017134 with value 9191 (obs_event_field_concept_id 1147165, M3). Any syndrome,
   including the empty one, because the row uses only items 79 and 74. E8: explicit links only. */
with
idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 19
 and fr.fact_id_1 = co.condition_occurrence_id
 and fr.relationship_concept_id = 44818768
 and fr.domain_concept_id_2 = 27
join @cdm.observation f
  on f.observation_event_id = fr.fact_id_2
 and f.obs_event_field_concept_id = 1147165
 and f.person_id = co.person_id
where co.visit_occurrence_id is null
  and co.condition_status_concept_id is null
  and co.condition_start_date < i.index_date
  and f.observation_concept_id = 37017134
  and f.value_as_concept_id = 9191
