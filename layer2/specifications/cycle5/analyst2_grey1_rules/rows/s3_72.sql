with car as (
  select fr.fact_id_1 as observation_id
  from @cdm.fact_relationship fr
  join @cdm.observation g on g.observation_id = fr.fact_id_2
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id in (44818768, 44818866)
    and g.obs_event_field_concept_id = 1147138
  union
  select o.observation_id
  from @cdm.observation o
  where o.visit_occurrence_id is null
    and coalesce(o.obs_event_field_concept_id, 0) = 0
)
select o.person_id
from @cdm.observation o
join car on car.observation_id = o.observation_id
join @cdm.visit_occurrence v on v.person_id = o.person_id and v.visit_concept_id = 9203
where o.observation_date between v.visit_start_date - 365 and v.visit_start_date
