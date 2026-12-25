with ed as (
  select person_id, min(visit_start_date) as index_date
  from @cdm.visit_occurrence
  where visit_concept_id = 9203
  group by person_id
),
inf as (
  select c.person_id, c.condition_occurrence_id
  from @cdm.condition_occurrence c
  join ed on ed.person_id = c.person_id
  where c.visit_occurrence_id is null
    and c.condition_start_date < ed.index_date
),
lnk as (
  select fr.fact_id_1 as condition_id, fr.fact_id_2 as organism_id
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
select distinct i.person_id
from inf i
join lnk on lnk.condition_id = i.condition_occurrence_id
join @cdm.observation f
  on f.observation_event_id = lnk.organism_id
 and f.person_id = i.person_id
where f.obs_event_field_concept_id = 1147165
  and f.observation_concept_id = 37017134
  and f.value_as_concept_id = 9191
