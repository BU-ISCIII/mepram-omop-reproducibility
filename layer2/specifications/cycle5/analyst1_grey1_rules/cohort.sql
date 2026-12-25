/* Cohort (ASSUMPTIONS_REVISED R1, R2). Index = start of the single 9203 ED visit (P2; fallback P3). Sepsis = item 46 Yes: CONDITION_OCCURRENCE in desc(132797 Sepsis) with the ED visit and without status 32890 (S2, S1, P5). BC+ = item 95 Yes: culture MEASUREMENT value 9191 linked (1147049) to a SPECIMEN 4001225 Blood specimen (M1, M6) */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
seps as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                    where ca.ancestor_concept_id = 132797)
    and co.visit_occurrence_id is not null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
),
bc as (
  select m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
)
select i.person_id,
       i.index_date,
       case when i.person_id in (select person_id from seps) then 1 else 0 end as sepsis,
       case when i.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from idx i
