with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
sep as (
  select distinct c.person_id
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select ca.descendant_concept_id
                                   from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 132797)
),
bcp as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select p.person_id,
       i.index_date,
       case when s.person_id is not null then 1 else 0 end as sepsis,
       case when b.person_id is not null then 1 else 0 end as bc_positive
from @cdm.person p
left join idx i on i.person_id = p.person_id
left join sep s on s.person_id = p.person_id
left join bcp b on b.person_id = p.person_id
