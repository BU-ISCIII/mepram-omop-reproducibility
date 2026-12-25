with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
carrier as (
  select c.person_id, c.observation_date
  from @cdm.fact_relationship fr
  join @cdm.observation g
    on g.observation_id = fr.fact_id_2
  join @cdm.observation c
    on c.observation_id = fr.fact_id_1
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and g.obs_event_field_concept_id = 1147138
)
select distinct c.person_id
from carrier c
join idx i on i.person_id = c.person_id
where c.observation_date between i.index_date - 365 and i.index_date
