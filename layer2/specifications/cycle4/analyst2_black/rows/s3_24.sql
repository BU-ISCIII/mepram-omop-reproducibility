with neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4120294, 37205044)
),
src (concept_id) as (
  values (4149860), (4012228), (40304491), (4118585), (40319943), (44813617)
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
   or co.condition_source_concept_id in (select concept_id from src)
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or o.observation_source_concept_id in (select concept_id from src))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative',
      'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
union
select o.person_id from @cdm.observation o
where o.value_as_concept_id in (select concept_id from cs)
  and o.observation_concept_id in (3019237, 37158808, 37158809, 46234707, 46234710, 4303401,
      3025141, 4160001, 46234706)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
