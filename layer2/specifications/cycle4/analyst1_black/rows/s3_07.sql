select p.person_id
from @cdm.person p
where p.gender_concept_id = 8507
   or (coalesce(p.gender_concept_id, 0) = 0 and p.gender_source_concept_id = 8507)
