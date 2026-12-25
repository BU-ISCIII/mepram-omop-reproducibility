/* Age on admission to the ED in completed years from the date of birth to the index date (P1: item 4 is not loaded, so the item-4 branch is removed; N1). Index as cohort.sql (P2, P3) */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
)
select p.person_id,
       case when p.birth_datetime is not null
              then date_part('year', age(i.index_date::timestamp, p.birth_datetime))::numeric
            when p.month_of_birth is not null and p.day_of_birth is not null
              then date_part('year', age(i.index_date::timestamp,
                             make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)::timestamp))::numeric
            else (extract(year from i.index_date) - p.year_of_birth)::numeric end as age
from @cdm.person p
join idx i on i.person_id = p.person_id
