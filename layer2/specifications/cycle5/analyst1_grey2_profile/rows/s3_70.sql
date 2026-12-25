/* s3_70 Non-prosthetic surgery < last 12 months (item 63 Yes): exact 4301351 Surgical procedure (its descendants include prosthetic surgery, item 64, and 4004517 Ambulatory surgery, item 65); "History of surgery" = history attribute + 4301351. Revised: 1340218 History of event within 1 year and 1340216 History of event within 1 month added to the history attributes, because the instance records item 63 as 1340218 + 4301351 (achilles 822: 196; negation 4166732 + 4301351) (G4 revised; E4) */
with
cs as (select 4301351 as concept_id),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select po.person_id from @cdm.procedure_occurrence po where po.procedure_concept_id in (select concept_id from cs)
union
select co.person_id from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340204, 4214956, 4215685, 1340218, 1340216)
        and o.value_as_concept_id in (select concept_id from cs)))
