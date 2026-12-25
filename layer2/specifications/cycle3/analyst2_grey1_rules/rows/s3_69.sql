with org as (
  select o.observation_id, o.person_id, o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
),
col as (
  select fr.fact_id_1 as carrier_id, fr.fact_id_2 as org_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id in (44818768, 44818866)
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id in (44818768, 44818866)
)
select distinct g.person_id
from col c
join org g on g.observation_id = c.org_id
where c.carrier_id not in (select observation_id from org)
  and g.observation_concept_id <> 4259632
