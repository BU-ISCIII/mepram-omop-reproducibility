-- s3_06 Over 65 (item 8 Yes): completed years from the date of birth to the index date >= 66 (P1: item 8 Yes is exactly this set; item 4 not loaded; P2: index date)
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
),
ages as (
  select p.person_id,
         extract(year from age(i.index_date::timestamp,
           coalesce(p.birth_datetime::date,
                    make_date(p.year_of_birth, coalesce(p.month_of_birth, 7), coalesce(p.day_of_birth, 1)))::timestamp
         ))::numeric as age_years
  from @cdm.person p
  join idx i on i.person_id = p.person_id
)
select a.person_id
from ages a
where a.age_years >= 66
