select p.person_id
from @cdm.person p
where p.gender_concept_id = 8507
   or (coalesce(p.gender_concept_id, 0) = 0
       and lower(trim(coalesce(p.gender_source_value, ''))) in ('0', 'm', 'male', 'h', 'hombre', 'varon', 'varón'))
