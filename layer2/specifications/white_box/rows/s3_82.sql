-- White box: Intra-abdominal
select person_id from @cdm.condition_occurrence where condition_status_concept_id = 32890 and condition_concept_id = 4028062
