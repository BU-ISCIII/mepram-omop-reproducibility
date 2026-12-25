-- age.sql (rev 3): age on admission = completed years between the date of birth (item 3) and the index date (P1: item 4 is not loaded; P2: index date = start of the ED visit)
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select p.person_id,
       extract(year from age(i.index_date::timestamp,
         coalesce(p.birth_datetime::date,
                  make_date(p.year_of_birth, coalesce(p.month_of_birth, 7), coalesce(p.day_of_birth, 1)))::timestamp
       ))::numeric as age
from @cdm.person p
join idx i on i.person_id = p.person_id
