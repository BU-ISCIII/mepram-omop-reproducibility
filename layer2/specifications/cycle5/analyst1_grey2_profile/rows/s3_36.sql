/* s3_36 Solid neoplasm (item 20 = 2 or 3): exact 443392 Malignant neoplastic disease and 432851 Metastatic malignant neoplasm, as condition, non-negated observation or history-of value. Revised: the instance records item 20 as 1340204 + 443392 (583) or 1340204 + 432851 (289), with negation 40481925 + 443392 (2703) (achilles 822); item-21 cancer types are stored under the same 1340204 attribute (196360, 4311499, 200962, 4246127, 4114221, 439392, 138996, 81250, ...), so descendants would count them whatever item 20 was; no metastasis measurement exists (achilles 1800), so that branch is dropped (E3, E7) */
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
