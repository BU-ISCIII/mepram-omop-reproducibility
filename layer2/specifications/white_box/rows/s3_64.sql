-- White box: Other indwelling devices
select person_id from @cdm.observation where observation_concept_id = 1340204 and value_as_concept_id in (37204303)
