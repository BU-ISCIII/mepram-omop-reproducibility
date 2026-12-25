/* s3_63 Venous catheter (item 68 Yes): devices desc(4124377 Venous catheter, 4179206 Central venous catheter, 4161814 PICC) + 4121349 Vascular catheter; procedures desc(4052413 Central venous cannula insertion, 4214115 Catheterization of vein); "CVC in situ" = 1340204 + 4052413 */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4124377, 4179206, 4161814, 4052413, 4214115)
  union select 4121349
),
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
        and o.value_as_concept_id in (select concept_id from cs)))
