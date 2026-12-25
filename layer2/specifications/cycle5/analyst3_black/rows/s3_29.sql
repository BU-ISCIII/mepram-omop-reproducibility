with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (37162916)
  union
  select concept_id from @cdm.concept where concept_id in (4178904)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
),
att as (
  select concept_id from @cdm.concept where concept_id in (46234710, 46234706)
)
select person_id from @cdm.condition_occurrence
where condition_concept_id in (select concept_id from cs)
union
select person_id from @cdm.observation
where observation_concept_id in (select concept_id from cs)
  and coalesce(value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(value_as_number, 1) <> 0
  and lower(trim(coalesce(value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
union
select person_id from @cdm.observation
where value_as_concept_id in (select concept_id from cs)
  and observation_concept_id in (select concept_id from att)
  and coalesce(qualifier_concept_id, 0) not in (select concept_id from neg)
union
select person_id from @cdm.measurement
where measurement_concept_id in (select concept_id from cs)
  and coalesce(value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(value_as_number, 1) <> 0
union
select person_id from @cdm.measurement
where value_as_concept_id in (select concept_id from cs)
union
select person_id from @cdm.measurement
where measurement_concept_id in (3020891, 4302666)
  and value_as_concept_id in (4328749, 45876384, 437663, 4178904, 37162916)
