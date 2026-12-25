/* s3_43 Liver disease (item 25 = 1 or 2; item 26 K70-K77, B15-B19): desc(194984 Disease of liver, 4291005 Viral hepatitis) minus desc(438112 Neoplastic disease). Revised: the item-21 value 4246127 Malignant neoplasm of liver (1340204, 23 records, achilles 822) lies in desc(194984) and desc(438112); item 25 is 1340204 / 40481925 + 194984 (307 / 3586) and the item-26 types 200763, 201612, 4012113, 194990, 4267417 lie outside desc(438112) (E3) */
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
