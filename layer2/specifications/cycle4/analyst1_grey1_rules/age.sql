select p.person_id,
       cast(date_part('year', age(v.visit_start_date::timestamp,
         (case when p.month_of_birth is not null and p.day_of_birth is not null
               then make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)
               else coalesce(p.birth_datetime::date, make_date(p.year_of_birth, 7, 1)) end)::timestamp)) as numeric) as age
from @cdm.person p
join @cdm.visit_occurrence v on v.person_id = p.person_id and v.visit_concept_id = 9203
