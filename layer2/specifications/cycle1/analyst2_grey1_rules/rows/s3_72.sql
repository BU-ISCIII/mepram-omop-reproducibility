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
)
select c.person_id
from @cdm.observation c
join idx i on i.person_id = c.person_id
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27 and fr.fact_id_1 = c.observation_id and fr.domain_concept_id_2 = 27
join @cdm.observation g on g.observation_id = fr.fact_id_2
where fr.relationship_concept_id in (44818768, 44818866)
  and c.visit_occurrence_id is null
  and coalesce(c.obs_event_field_concept_id, 0) not in (1147138, 1147729)
  and g.obs_event_field_concept_id in (1147138, 1147729)
  and c.observation_date between i.index_date - 365 and i.index_date
