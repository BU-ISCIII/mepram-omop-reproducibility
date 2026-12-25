with idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date)
                   from @cdm.visit_occurrence v
                   where v.person_id = p.person_id
                     and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365
                   from @cdm.observation_period op
                   where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
  union select 132797
  except
  select x.descendant_concept_id
  from @cdm.concept_ancestor x
  where x.ancestor_concept_id = 196236
),
sepsis_p as (
  select distinct c.person_id
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from sep)
),
bc_p as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc_p b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
