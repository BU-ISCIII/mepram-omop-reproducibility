/* s3_24 Symptom Tenesmus (item 33 = 7): desc(4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder); E2: source concepts 4149860 Tenesmus (SNOMED, deprecated, no Maps to) and 45908185 Tenesmus (CIEL) */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4120294, 37205044)
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
   or co.condition_source_concept_id in (4149860, 45908185)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and (((o.observation_concept_id in (select concept_id from cs)
         or o.observation_source_concept_id in (4149860, 45908185))
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (46234710, 3019237, 37158808, 37158809, 4303401, 46234707, 46234706)
        and o.value_as_concept_id in (select concept_id from cs)))
