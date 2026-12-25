-- White box: Dysuria
select person_id from @cdm.condition_occurrence where condition_concept_id = 197684 or (condition_concept_id = 0 and condition_source_concept_id = 197684)
