-- Specimens, to tell the blood cultures (specimen 4001225, Blood specimen)
-- from the other cultures.
select specimen_id,
       person_id,
       specimen_concept_id
from @cdm.specimen;
