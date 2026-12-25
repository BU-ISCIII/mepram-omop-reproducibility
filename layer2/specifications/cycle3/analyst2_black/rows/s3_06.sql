with idx as (
  select p.person_id, coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
rec as (
  select distinct on (x.person_id) x.person_id, x.v
  from (
    select o.person_id, o.value_as_number as v, o.observation_date as d
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 4314456, 3007191, 3023631)
      and o.value_as_number between 0 and 120
    union all
    select m.person_id, m.value_as_number, m.measurement_date
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 4314456, 3007191, 3023631)
      and m.value_as_number between 0 and 120
  ) x
  join idx i on i.person_id = x.person_id
  order by x.person_id, abs(x.d - i.index_date), x.v
),
ag as (
  select i.person_id,
         coalesce(r.v,
           case
             when p.birth_datetime is not null
               then date_part('year', age(i.index_date::timestamp, p.birth_datetime::date::timestamp))
             when p.month_of_birth is not null and p.day_of_birth is not null
               then date_part('year', age(i.index_date::timestamp,
                                          make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)::timestamp))
             else date_part('year', i.index_date) - p.year_of_birth
           end)::numeric as age
  from idx i
  join @cdm.person p on p.person_id = i.person_id
  left join rec r on r.person_id = i.person_id
)
select person_id
from ag
where age >= 66
