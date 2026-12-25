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
histp as (
  select generate_series(1340204, 1340226) as concept_id
  union all
  select unnest(array[4214956, 3002660])
),
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 255848, 4175297, 4028062, 196152, 4195847, 3655135, 195856,
    192956, 81902, 4028265, 4119460, 201093, 4320030, 435613, 4029043, 443600, 4028070, 435785,
    4147498, 4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262, 4044878, 4181583,
    257011, 4226263, 4283893, 372328, 72410, 4262590, 141663, 80482, 4129391, 4193988, 4200518,
    199067, 4328373, 37016308)
  union
  select 4170143
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (194984, 439727, 4267414, 132736, 4202922, 132797, 196236)
)
select co.person_id from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from inf)
  and (co.condition_start_date < i.index_date or co.condition_status_concept_id = 32906)
union
select o.person_id from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from inf)
  and o.observation_date < i.index_date
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative',
      'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
union
select o.person_id from @cdm.observation o
where o.value_as_concept_id in (select concept_id from inf)
  and o.observation_concept_id in (select concept_id from histp)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
