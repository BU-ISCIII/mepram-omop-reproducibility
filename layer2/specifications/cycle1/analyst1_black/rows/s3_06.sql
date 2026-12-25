-- s3_06 Over 65: age >= 66 completed years at the index date (item 8 derived from item 4), G14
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
  select x.person_id, x.age_value,
         row_number() over (partition by x.person_id
                            order by abs(x.rec_date - i.index_date), x.age_value desc) as rn
  from (
    select o.person_id, o.observation_date as rec_date, o.value_as_number as age_value
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 3007191, 3023631, 4314456, 40766621)
      and o.value_as_number between 0 and 130
    union all
    select m.person_id, m.measurement_date, m.value_as_number
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 3007191, 3023631, 4314456, 40766621)
      and m.value_as_number between 0 and 130
  ) x
  join idx i on i.person_id = x.person_id
),
calc as (
  select i.person_id,
         extract(year from age(i.index_date::timestamp,
           coalesce(p.birth_datetime::date,
                    make_date(p.year_of_birth, coalesce(p.month_of_birth, 7), coalesce(p.day_of_birth, 1)))::timestamp
         ))::numeric as age_value
  from idx i
  join @cdm.person p on p.person_id = i.person_id
),
ages as (
  select c.person_id, coalesce(r.age_value, c.age_value) as age_years
  from calc c
  left join rec r on r.person_id = c.person_id and r.rn = 1
)
select a.person_id
from ages a
where a.age_years >= 66
