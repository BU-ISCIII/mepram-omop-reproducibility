/* Cohort (revised). person: every PERSON (G1). index_date: visit_start_date of the ED visit, visit_concept_id 9203
   (P2: one per person, = item 2), any visit as fallback. sepsis: CONDITION_OCCURRENCE in desc(132797 Sepsis) (S2, H1).
   bc_positive: at least one blood culture record with item 95 Yes = culture MEASUREMENT with value_as_concept_id 9191
   whose measurement_event_id (meas_event_field_concept_id 1147049 specimen.specimen_id) is a SPECIMEN 4001225
   Blood specimen (M1, M5, M6), whatever its date (brief section 3). */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id)) as index_date
  from @cdm.person p
),
sepsis_p as (
  select distinct co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                    where ca.ancestor_concept_id = 132797)
),
bc_p as (
  select distinct m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id = 4001225
)
select i.person_id,
       i.index_date::date as index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bc_p b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
