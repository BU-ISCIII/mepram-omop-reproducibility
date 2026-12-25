-- All condition occurrences: symptoms, signs, sepsis, site of infection
-- (condition_status_concept_id 32890, Admission diagnosis) and prior
-- infections (infectious-syndrome concepts without status). The source concept
-- keeps the symptom whose concept has no standard equivalent (concept 0).
select condition_occurrence_id,
       person_id,
       condition_concept_id,
       condition_status_concept_id,
       condition_start_date,
       condition_source_value,
       condition_source_concept_id
from @cdm.condition_occurrence;
