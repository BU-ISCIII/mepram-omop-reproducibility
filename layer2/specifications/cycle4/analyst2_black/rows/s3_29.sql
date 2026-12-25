with neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37162916, 4141062)
  union
  select 4178904
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative',
      'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
union
select o.person_id from @cdm.observation o
where o.value_as_concept_id in (select concept_id from cs)
  and o.observation_concept_id in (4217210, 4160001, 46234706)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cs)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(m.value_as_number, 1) <> 0
  and lower(trim(coalesce(m.value_source_value, ''))) not in ('0', 'no', 'n', 'false', 'negative',
      'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
union
select m.person_id from @cdm.measurement m
where m.value_as_concept_id in (select concept_id from cs)
   or (m.measurement_concept_id in (3020891, 4302666, 3006322, 3025085, 3022060, 4143731, 4174894, 4215364)
       and ((m.value_as_number > 38 and m.value_as_number <= 45)
            or m.value_as_concept_id in (4328749, 45876384, 4084765)))
