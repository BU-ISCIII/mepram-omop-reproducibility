/* s3_36 Solid neoplasm (item 20 = 2 or 3), revised: the item-20 answers only, exact 443392 Malignant neoplastic disease
   (non-metastatic, also the concept of the No row 40481925 + 443392) and 432851 Metastatic malignant neoplasm
   (metastatic, a descendant of 443392, so H4 adds no extra row). Descendants are not used: item 21 (cancer type, ICD-10
   C00-D49) writes its codes under the same 1340204 attribute (achilles 822: 196360, 4311499, 138996, 36769180, ...),
   and H3 states that item 21 can hold a code when item 20 is No. The measurement branch is dropped (36769180 occurs
   only as an item-21 value). H2, H3, H4, E11. */
with
cs as (select unnest(array[443392, 432851]) as concept_id),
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
