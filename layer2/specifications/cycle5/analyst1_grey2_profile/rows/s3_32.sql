/* s3_32 Hypothermia < 36 C (item 36 = 1): desc(435371 Hypothermia) + 3661548 Body temperature below reference range, as condition, non-negated observation or measurement. Revised: the body-temperature fallback is dropped because item 36 is recorded for every person (achilles 400 / ext05: 4337838 Temperature normal 2439 + 4178904 1168 + 435371 Hypothermia 248 = 3855) and the fallback did not recognise 4337838 as an item-36 answer (G11 revised; E7) */
with
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
hypo as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 435371
  union select 3661548
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from hypo)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hypo)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none')
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from hypo)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(m.value_as_number, 1) <> 0
