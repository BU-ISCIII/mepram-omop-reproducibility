with idx as (
  select p.person_id,
         coalesce(ed.d, lv.d, op.d) as index_date
  from @cdm.person p
  left join (select vo.person_id, min(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              where vo.visit_concept_id in (9203, 262)
              group by vo.person_id) ed on ed.person_id = p.person_id
  left join (select vo.person_id, max(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              group by vo.person_id) lv on lv.person_id = p.person_id
  left join (select opx.person_id, min(opx.observation_period_start_date) as d
               from @cdm.observation_period opx
              group by opx.person_id) op on op.person_id = p.person_id
),
rec as (
  select x.person_id, x.v,
         row_number() over (partition by x.person_id order by abs(x.d - i.index_date), x.rid) as rn
  from (
    select o.person_id, o.value_as_number as v, o.observation_date as d, o.observation_id as rid
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 3007191, 3023631, 4314456)
      and o.value_as_number between 0 and 120
    union all
    select m.person_id, m.value_as_number, m.measurement_date, m.measurement_id
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 3007191, 3023631, 4314456)
      and m.value_as_number between 0 and 120
  ) x
  join idx i on i.person_id = x.person_id
),
calc as (
  select p.person_id,
         case
           when p.birth_datetime is not null
             then date_part('year', age(i.index_date, cast(p.birth_datetime as date)))
           when p.month_of_birth is not null and p.day_of_birth is not null
             then date_part('year', age(i.index_date, make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)))
           else extract(year from i.index_date) - p.year_of_birth
         end as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
)
select c.person_id,
       cast(coalesce(r.v, c.age) as numeric) as age
from calc c
left join rec r on r.person_id = c.person_id and r.rn = 1
where coalesce(r.v, c.age) is not null
