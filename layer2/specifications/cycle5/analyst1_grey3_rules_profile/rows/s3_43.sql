/* s3_43 Liver disease (item 25 = 1 or 2, item 26 K70-K77, B15-B19), revised: desc(194984 Disease of liver, 4291005 Viral
   hepatitis) minus desc(438112 Neoplastic disease). Item 21 writes C22 as 4246127 Malignant neoplasm of liver under the
   same 1340204 attribute (achilles 822, 23 records), and 4246127 descends from 194984. It is not item 25 (H2, E3, E11).
   No item-25 level or item-26 code is a neoplasm, so no liver answer is lost. Template C otherwise unchanged. */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (194984, 4291005)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 438112
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340204, 4214956)
        and o.value_as_concept_id in (select concept_id from cs)))
