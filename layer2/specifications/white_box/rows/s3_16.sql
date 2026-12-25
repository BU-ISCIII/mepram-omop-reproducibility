-- White box: Pain in the renal fossa
select person_id from @cdm.condition_occurrence where condition_concept_id = 4012551 or (condition_concept_id = 0 and condition_source_concept_id = 4012551)
