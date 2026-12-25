with idx as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
org as (
  select o.observation_id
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
select distinct k.person_id
from col c
join org g on g.observation_id = c.org_id
join @cdm.observation k on k.observation_id = c.carrier_id
join idx i on i.person_id = k.person_id
where c.carrier_id not in (select observation_id from org)
  and k.observation_date between i.index_date - 365 and i.index_date
