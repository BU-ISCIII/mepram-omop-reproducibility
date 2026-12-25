with ed as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
op as (
  select op0.person_id, min(op0.observation_period_start_date) + 365 as d
  from @cdm.observation_period op0
  group by op0.person_id
),
ix as (
  select p.person_id, coalesce(e.index_date, o.d)::date as index_date,
         p.birth_datetime, p.year_of_birth, p.month_of_birth, p.day_of_birth
  from @cdm.person p
  left join ed e on e.person_id = p.person_id
  left join op o on o.person_id = p.person_id
),
ag as (
  select x.person_id,
         (case
            when x.birth_datetime is not null
              then date_part('year', age(x.index_date::timestamp, x.birth_datetime::date::timestamp))
            when x.month_of_birth is not null and x.day_of_birth is not null
              then date_part('year', age(x.index_date::timestamp,
                                         make_date(x.year_of_birth, x.month_of_birth, x.day_of_birth)::timestamp))
            else date_part('year', x.index_date) - x.year_of_birth
          end)::numeric as age
  from ix x
)
select person_id
from ag
where age >= 66
