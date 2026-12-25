with neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
hist as (
  select generate_series(1340204, 1340226) as concept_id
  union all
  select unnest(array[4214956, 4215685, 4207283, 3021806, 3027619, 40770405, 3002660, 3035885,
    4160039, 4160001, 46234706])
),
pa as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1242869, 40481840, 4152780)
),
cs as (
  select concept_id from pa
  union
  select 37204304
)
select de.person_id from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from cs)
union
select po.person_id from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs)
union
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
where o.value_as_concept_id in (select concept_id from pa)
  and o.observation_concept_id in (select concept_id from hist)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id from @cdm.observation o
where o.value_as_concept_id = 37204304
  and o.observation_concept_id in (1340216, 1340217, 1340218, 1340220, 1340221, 1340222, 1340223,
                                   1340226)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
