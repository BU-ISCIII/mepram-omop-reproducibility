with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
adm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (8715, 4205408)
),
pos as (
  select o.observation_id, o.person_id, o.observation_concept_id, o.observation_source_concept_id,
         o.value_as_concept_id, o.observation_date
  from @cdm.observation o
  where coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative',
        'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
),
g as (
  select x.person_id, x.observation_id
  from pos x
  where x.value_as_concept_id in (select concept_id from adm)
    and x.observation_concept_id in (1340204, 4214956, 3002660, 3035885, 4160039, 4160001, 46234706)
  union
  select x.person_id, x.observation_id
  from pos x join idx i on i.person_id = x.person_id
  where x.observation_concept_id = 3019044
     or (x.observation_concept_id in (select concept_id from adm)
         and (x.observation_date < i.index_date
              or x.value_as_concept_id in (4188539, 45877994, 4135944, 45879152, 9191, 45884084,
                                           4181412, 45879438)))
)
select x.person_id from pos x
where x.value_as_concept_id in (select concept_id from adm)
  and x.observation_concept_id in (1340216, 1340217, 1340221, 1340223)
union
select x.person_id from pos x
where x.observation_source_concept_id = 765465
union
select x.person_id from pos x
join idx i on i.person_id = x.person_id
where x.observation_concept_id in (select concept_id from adm)
  and x.observation_date between i.index_date - 31 and i.index_date - 1
union
select po.person_id from @cdm.procedure_occurrence po
join idx i on i.person_id = po.person_id
where po.procedure_concept_id in (select concept_id from adm)
  and po.procedure_date between i.index_date - 31 and i.index_date - 1
union
select g.person_id from g
group by g.person_id
having count(distinct g.observation_id) >= 2
