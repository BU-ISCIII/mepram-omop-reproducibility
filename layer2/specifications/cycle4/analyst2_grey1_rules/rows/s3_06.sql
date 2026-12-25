with idx as (
  select p.person_id, coalesce(v.d, op.d + 365) as index_date
  from @cdm.person p
  left join (select person_id, min(visit_start_date) as d from @cdm.visit_occurrence
             where visit_concept_id = 9203 group by person_id) v on v.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
b as (
  select p.person_id, p.year_of_birth,
         coalesce(p.birth_datetime::date,
                  make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)) as dob
  from @cdm.person p
),
a as (
  select b.person_id,
         case when b.dob is not null
              then date_part('year', age(i.index_date::timestamp, b.dob::timestamp))
              else date_part('year', i.index_date::timestamp) - b.year_of_birth end as age
  from b join idx i on i.person_id = b.person_id
)
select a.person_id from a where a.age >= 66
