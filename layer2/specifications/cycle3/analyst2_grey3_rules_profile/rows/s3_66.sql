with idx as (
  select p.person_id, coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
inf as (
  select co.person_id, co.condition_occurrence_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.visit_occurrence_id is null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
),
org as (
  select i.person_id, i.condition_start_date, fr.fact_id_2 as organism_observation_id
  from inf i
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 19
   and fr.fact_id_1 = i.condition_occurrence_id
   and fr.domain_concept_id_2 = 27
   and fr.relationship_concept_id = 44818768
)
select distinct g.person_id
from org g
join idx x on x.person_id = g.person_id
join @cdm.observation f
  on f.obs_event_field_concept_id = 1147165
 and f.observation_event_id = g.organism_observation_id
 and f.person_id = g.person_id
where f.observation_concept_id = 37017134
  and f.value_as_concept_id = 9191
  and g.condition_start_date < x.index_date
