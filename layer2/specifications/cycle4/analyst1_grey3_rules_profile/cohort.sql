with
ix as (
  select p.person_id, min(vo.visit_start_date) as index_date
  from @cdm.person p
  left join @cdm.visit_occurrence vo on vo.person_id = p.person_id and vo.visit_concept_id = 9203
  group by p.person_id
),
sep as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 132797
    except
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 196236)
),
bc as (
  select m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
)
select ix.person_id,
       ix.index_date::date as index_date,
       case when exists (select 1 from sep where sep.person_id = ix.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc where bc.person_id = ix.person_id) then 1 else 0 end as bc_positive
from ix
