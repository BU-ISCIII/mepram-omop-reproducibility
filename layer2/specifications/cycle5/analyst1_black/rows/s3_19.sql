/* s3_19 Symptom Skin lesions (item 33 = 13): desc(4316083 Skin lesion) minus infections (desc 432250 Infectious disease and the skin/soft-tissue infection set of item 45 = 6 / item 75 = 7) */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4316083)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 201093, 4320030, 435613, 133566)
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
    or (o.observation_concept_id in (46234710, 3019237, 37158808, 37158809, 4303401, 46234707, 46234706)
        and o.value_as_concept_id in (select concept_id from cs)))
