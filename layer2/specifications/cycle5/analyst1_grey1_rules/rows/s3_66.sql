/* s3_66 MDRO previous infection dated before the index (items 74, 79). L1: previous-infection CONDITION (no visit) linked by FACT_RELATIONSHIP 19-27 (44818768/44818866) to its organism OBSERVATION (1147138, M2); M3: MDRO flag linked to the organism by 1147165 with 9191. Date < index (E11) */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
pinf as (
  select co.person_id, co.condition_occurrence_id as cid
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.visit_occurrence_id is null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.condition_start_date < i.index_date
),
lnk as (
  select f.fact_id_1 as cid, f.fact_id_2 as oid
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 19 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id in (44818768, 44818866)
  union
  select f.fact_id_2, f.fact_id_1
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 19
    and f.relationship_concept_id in (44818768, 44818866)
)
select distinct p.person_id
from pinf p
join lnk l on l.cid = p.cid
join @cdm.observation g on g.observation_id = l.oid and g.obs_event_field_concept_id = 1147138
join @cdm.observation f on f.observation_event_id = g.observation_id and f.obs_event_field_concept_id = 1147165
where f.value_as_concept_id = 9191
