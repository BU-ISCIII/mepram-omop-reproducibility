/* s3_69 Previous colonisation with organism filled (items 81-85). L2: carrier OBSERVATION linked by FACT_RELATIONSHIP 27-27 to the organism OBSERVATION of its chain (linked to the culture by 1147138, M2); no organism = 4259632 (M2), excluded. No date restriction (E11) */
with
col as (
  select f.fact_id_1 as car_id, f.fact_id_2 as org_id
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id in (44818768, 44818866)
)
select distinct g.person_id
from col c
join @cdm.observation g on g.observation_id = c.org_id and g.obs_event_field_concept_id = 1147138
join @cdm.observation k on k.observation_id = c.car_id and coalesce(k.obs_event_field_concept_id, 0) <> 1147138
where g.observation_concept_id <> 4259632
