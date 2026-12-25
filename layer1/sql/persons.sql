-- One row per person with the emergency department visit of the episode.
-- The ETL creates exactly one visit_occurrence per person.
select p.person_id,
       p.person_source_value,
       p.gender_concept_id,
       p.birth_datetime::date as birth_date,
       v.visit_start_date
from @cdm.person p
join @cdm.visit_occurrence v on v.person_id = p.person_id;
