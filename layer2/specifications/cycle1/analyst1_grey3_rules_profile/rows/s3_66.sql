-- s3_66 MDRO infection < last 12 months, revised: previous-infection CONDITION_OCCURRENCE (visit and condition status NULL, L1, P5) dated strictly before the index date, linked by FACT_RELATIONSHIP 44818768 Has causative agent or 44818866 Causative agent of to its organism OBSERVATION (L1, M2), whose MDRO flag OBSERVATION 37017134 + desc (obs_event_field_concept_id 1147165) has value 9191 Yes (M3)
with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
inf as (
  select co.condition_occurrence_id, co.person_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.visit_occurrence_id is null
    and co.condition_status_concept_id is null
),
inf_org as (
  select fr.fact_id_1 as condition_occurrence_id, fr.fact_id_2 as organism_id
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
),
mdro_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 37017134
),
mdro_yes as (
  select o.observation_event_id as organism_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147165
    and o.observation_concept_id in (select concept_id from mdro_cs)
    and o.value_as_concept_id = 9191
)
select distinct f.person_id
from inf f
join idx i on i.person_id = f.person_id
join inf_org g on g.condition_occurrence_id = f.condition_occurrence_id
join mdro_yes y on y.organism_id = g.organism_id
where f.condition_start_date < i.index_date
