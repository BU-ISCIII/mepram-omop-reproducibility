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
pinf as (
  select co.person_id, co.condition_occurrence_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.visit_occurrence_id is null
    and co.condition_status_concept_id is null
    and co.condition_start_date < i.index_date
),
porg as (
  select p.person_id, fr.fact_id_2 as org_id
  from pinf p
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 19 and fr.fact_id_1 = p.condition_occurrence_id
   and fr.domain_concept_id_2 = 27
  where fr.relationship_concept_id in (44818768, 44818866)
  union
  select p.person_id, fr.fact_id_1
  from pinf p
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_2 = 19 and fr.fact_id_2 = p.condition_occurrence_id
   and fr.domain_concept_id_1 = 27
  where fr.relationship_concept_id in (44818768, 44818866)
)
select po.person_id
from porg po
join @cdm.observation f on f.observation_event_id = po.org_id
where f.obs_event_field_concept_id in (1147165, 1147762)
  and f.value_as_concept_id = 9191
