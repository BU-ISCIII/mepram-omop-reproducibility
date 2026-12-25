-- White box: Over 65
select p.person_id from @cdm.person p join @cdm.visit_occurrence v on v.person_id = p.person_id where extract(year from age(v.visit_start_date, p.birth_datetime::date)) > 65
