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
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 196236
),
sepsis_p as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
    and co.visit_occurrence_id is not null
    and co.condition_status_concept_id is null
),
bc as (
  select m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id in (1147049, 1147822)
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
