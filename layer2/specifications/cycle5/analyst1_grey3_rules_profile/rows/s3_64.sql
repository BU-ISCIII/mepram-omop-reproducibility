/* s3_64 Other indwelling devices (item 73 Yes): exact generic concepts 37204303 Insertion procedure, 4169265 Device, 4060422 Catheter, 4223622 Implant (their descendants are other items' devices); history-of values also 37204304 Implantation procedure (Z97.8 Presence of other specified devices) */
with
cs as (select unnest(array[37204303, 4169265, 4060422, 4223622]) as concept_id),
hs as (select unnest(array[37204303, 37204304, 4169265, 4060422, 4223622]) as concept_id),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select po.person_id from @cdm.procedure_occurrence po where po.procedure_concept_id in (select concept_id from cs)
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
    or (o.observation_concept_id in (1340204, 4214956, 4215685)
        and o.value_as_concept_id in (select concept_id from hs)))
