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
ao as (
  select x.person_id, x.value_as_number,
         row_number() over (partition by x.person_id order by abs(x.d - i.index_date) nulls last) as rn
  from (
    select person_id, value_as_number, observation_date as d from @cdm.observation
    where observation_concept_id in (3022304, 4265453) and value_as_number is not null
    union all
    select person_id, value_as_number, measurement_date from @cdm.measurement
    where measurement_concept_id in (3022304, 4265453) and value_as_number is not null
  ) x
  join idx i on i.person_id = x.person_id
),
ag as (
  select p.person_id,
         coalesce(a.value_as_number,
           case
             when p.birth_datetime is not null
               then date_part('year', age(i.index_date, p.birth_datetime::date))
             when p.month_of_birth is not null and p.day_of_birth is not null
               then date_part('year', age(i.index_date, make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)))
             else extract(year from i.index_date) - p.year_of_birth
           end) as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
  left join ao a on a.person_id = p.person_id and a.rn = 1
)
select person_id
from ag
where floor(age) >= 66
