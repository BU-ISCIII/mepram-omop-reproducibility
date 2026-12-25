/* s3_06 Over 65 (item 8 Yes): a non-negated OBSERVATION 4010349 Age more than 65 years. Revised: the instance records item 8 only as a Yes row without value (achilles 800: 2457 persons; 822: no value_as_concept_id) and holds no negative row, so a person without the row answered No; the spec_start fallback to age >= 66 fired exactly for those persons and is dropped (G11 revised; E5, E7) */
with
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 4010349
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false')
