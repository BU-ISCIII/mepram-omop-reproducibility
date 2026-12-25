with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (37162916, 4141062)
  union
  select concept_id from @cdm.concept where concept_id in (4178904, 4260205)
),
tmp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3020891, 4302666, 3006322, 4218834, 3025163, 3025085, 3022060, 4174894)
),
vv as (
  select concept_id from @cdm.concept
  where concept_id in (45879562, 45878866, 37162916, 4178904, 437663, 4141062, 4260205)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
),
pr as (
  select c.person_id from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from cs)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from cs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
    and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none')
  union
  select m.person_id from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from cs)
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and not (coalesce(m.value_as_concept_id, 0) = 0 and coalesce(m.value_as_number, 1) = 0)
  union
  select m.person_id from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from tmp)
    and m.value_as_concept_id in (select concept_id from vv)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from tmp)
    and o.value_as_concept_id in (select concept_id from vv)
),
tv as (
  select x.person_id, x.value_as_number,
         row_number() over (partition by x.person_id order by abs(x.d - i.index_date) nulls last, x.d) as rn
  from (
    select person_id, value_as_number, measurement_date as d from @cdm.measurement
    where measurement_concept_id in (select concept_id from tmp) and value_as_number is not null
    union all
    select person_id, value_as_number, observation_date from @cdm.observation
    where observation_concept_id in (select concept_id from tmp) and value_as_number is not null
  ) x
  join idx i on i.person_id = x.person_id
)
select person_id from pr
union
select person_id from tv
where rn = 1
  and value_as_number > 38
  and not exists (select 1 from pr)
