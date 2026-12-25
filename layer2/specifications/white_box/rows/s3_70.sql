-- White box: Non-prosthetic surgery < last 12 months
select person_id from @cdm.observation where observation_concept_id = 1340218 and value_as_concept_id in (4301351)
