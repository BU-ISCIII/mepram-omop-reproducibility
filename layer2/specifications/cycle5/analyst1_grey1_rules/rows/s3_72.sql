/* s3_72 Colonisation record dated 0-365 days before the index (item 81; item 86 not used, E11). L2: carrier OBSERVATION on the colonisation date, found by its FACT_RELATIONSHIP 27-27 to the organism OBSERVATION of its chain (1147138, M2) */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
col as (
  select f.fact_id_1 as car_id, f.fact_id_2 as org_id
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id in (44818768, 44818866)
)
select distinct k.person_id
from col c
join @cdm.observation g on g.observation_id = c.org_id and g.obs_event_field_concept_id = 1147138
join @cdm.observation k on k.observation_id = c.car_id and coalesce(k.obs_event_field_concept_id, 0) <> 1147138
join idx i on i.person_id = k.person_id
where k.observation_date >= i.index_date - 365
  and k.observation_date <= i.index_date
