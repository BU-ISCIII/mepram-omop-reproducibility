with ed as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
fr_link as (
  select fr.fact_id_1 as condition_occurrence_id, fr.fact_id_2 as organism_observation_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 19 and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818768
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 19
    and fr.relationship_concept_id = 44818866
),
mdro as (
  select f.observation_event_id as organism_observation_id
  from @cdm.observation f
  where f.obs_event_field_concept_id = 1147165
    and f.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id = 37017134)
    and f.value_as_concept_id = 9191
)
select distinct co.person_id
from @cdm.condition_occurrence co
join ed on ed.person_id = co.person_id
join fr_link l on l.condition_occurrence_id = co.condition_occurrence_id
join mdro x on x.organism_observation_id = l.organism_observation_id
where co.visit_occurrence_id is null
  and co.condition_start_date < ed.index_date
