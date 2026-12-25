/* s3_59 Hospital admission < last 12 months (item 60 Yes): OBSERVATION with attribute 1340218 History of event within 1 year, 1340216 History of event within 1 month (inside the 12-month window, E11) or the generic 1340204 / 4214956, and a value in adm = desc(8715 Hospital admission, 4205408 Inpatient stay, 4150408 Previous multiple hospital admissions) + 3019044 History of Hospitalization + 1002132 Hospitalized in the last 6 months, minus ED/outpatient/day-hospital admissions and ICU admission (item 62); or a non-negated admission observation. Revised: the instance records item 60 as 1340218 + 8715 (achilles 822: 1926; negation 4166732 + 8715), which spec_start missed by matching history attributes exactly; the inpatient/ICU visit branch is dropped because the instance holds only ER visits (achilles 200/201) (G4, G7 revised; E4, E7) */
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
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from adm)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340218, 1340216, 1340204, 4214956)
        and o.value_as_concept_id in (select concept_id from adm)))
