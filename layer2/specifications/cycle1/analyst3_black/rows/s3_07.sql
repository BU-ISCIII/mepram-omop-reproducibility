select distinct p.person_id
from @cdm.person p
where p.gender_concept_id = 8507
