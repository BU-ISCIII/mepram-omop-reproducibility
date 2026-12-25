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
rec as (
  select x.person_id, x.val,
         row_number() over (partition by x.person_id
                            order by abs(x.d - i.index_date), x.rid) as rn
  from (
    select o.person_id, o.observation_date as d, o.observation_id::bigint as rid,
           o.value_as_number as val
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 3007191, 4314456)
      and o.value_as_number is not null
    union all
    select m.person_id, m.measurement_date, m.measurement_id::bigint, m.value_as_number
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 3007191, 4314456)
      and m.value_as_number is not null
  ) x
  join idx i on i.person_id = x.person_id
),
a as (
  select p.person_id,
         coalesce(r.val,
           case
             when p.birth_datetime is not null then
               date_part('year', age(i.index_date::timestamp, p.birth_datetime::date::timestamp))::numeric
             when p.month_of_birth is not null and p.day_of_birth is not null then
               date_part('year', age(i.index_date::timestamp,
                 make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)::timestamp))::numeric
             else (date_part('year', i.index_date::timestamp) - p.year_of_birth)::numeric
           end) as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
  left join rec r on r.person_id = p.person_id and r.rn = 1
)
select a.person_id from a where floor(a.age) >= 66
