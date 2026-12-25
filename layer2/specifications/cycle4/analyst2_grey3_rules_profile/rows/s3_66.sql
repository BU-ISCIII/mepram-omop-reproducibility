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
  select co.condition_occurrence_id, co.person_id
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
   and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768
  union
  select p.person_id, fr.fact_id_1
  from pinf p
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_2 = 19 and fr.fact_id_2 = p.condition_occurrence_id
   and fr.domain_concept_id_1 = 27 and fr.relationship_concept_id = 44818866
)
select distinct g.person_id
from porg g
join @cdm.observation f on f.observation_event_id = g.org_id
                       and f.person_id = g.person_id
where f.obs_event_field_concept_id = 1147165
  and f.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 37017134)
  and f.value_as_concept_id = 9191
