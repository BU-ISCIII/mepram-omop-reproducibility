/* s3_06 Over 65 (item 8 Yes). P1: item 8 is Yes exactly in the persons aged 66 or more in completed years on the index date, derived from the date of birth; age as age.sql. The 4010349 branch is removed (redundant, E7) */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
agecalc as (
  select p.person_id,
         case when p.birth_datetime is not null
                then date_part('year', age(i.index_date::timestamp, p.birth_datetime))::numeric
              when p.month_of_birth is not null and p.day_of_birth is not null
                then date_part('year', age(i.index_date::timestamp,
                               make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)::timestamp))::numeric
              else (extract(year from i.index_date) - p.year_of_birth)::numeric end as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
)
select a.person_id from agecalc a where a.age >= 66
