select p.person_id, extract(year from age(v.visit_start_date, p.birth_datetime::date)) as age from @cdm.person p join @cdm.visit_occurrence v on v.person_id = p.person_id
