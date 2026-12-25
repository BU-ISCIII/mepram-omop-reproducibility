/* s3_65 Ambulatory invasive procedures < last month (item 65 Yes): exact 4322976 Procedure (target of 405808008 Invasive procedure) + desc(4155973 Outpatient procedure, 4004517 Ambulatory surgery); E2: procedure_source_concept_id 40573496 Invasive procedure. Revised: 1340216 History of event within 1 month added to the history attributes, because the instance records item 65 as 1340216 + 4004517 (achilles 822: 502; negation 4166732 + 4004517 = 3353; sum 3855) (G4 revised; E4) */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4155973, 4004517)
  union select 4322976
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select po.person_id from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs) or po.procedure_source_concept_id = 40573496
union
select de.person_id from @cdm.device_exposure de where de.device_concept_id in (select concept_id from cs)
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
    or (o.observation_concept_id in (1340204, 4214956, 4215685, 1340216)
        and o.value_as_concept_id in (select concept_id from cs)))
