with fr as (
  select f.fact_id_1 as car_id, f.fact_id_2 as org_id
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id = 44818768
  union
  select f.fact_id_2, f.fact_id_1
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id = 44818866
)
select distinct c.person_id
from fr
join @cdm.observation c on c.observation_id = fr.car_id
join @cdm.observation g on g.observation_id = fr.org_id
where c.visit_occurrence_id is null
  and g.obs_event_field_concept_id = 1147138
  and g.observation_concept_id <> 4259632
