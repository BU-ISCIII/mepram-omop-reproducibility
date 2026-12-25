/* s3_62 Hospital admission < last month (item 61 Yes): OBSERVATION 1340216 History of event within 1 month with a value in adm (same set as s3_59). Revised: the instance encodes the one-month window in the attribute (achilles 822: 1340216 + 8715 = 869; item 60 is 1340218 + 8715), so the spec_start date window, the two-record heuristic and the visit branch (only ER visits, achilles 200/201) are dropped (G7 revised; E4, E7) */
with
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
adm as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (8715, 4205408, 4150408)
  union select unnest(array[3019044, 1002132])
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4176269, 4224134, 4197818, 4123930, 4138933)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340216
  and o.value_as_concept_id in (select concept_id from adm)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
