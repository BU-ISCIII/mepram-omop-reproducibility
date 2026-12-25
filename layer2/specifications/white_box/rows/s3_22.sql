-- White box: Pollakiuria
select person_id from @cdm.observation where observation_concept_id = 4012368 and value_as_concept_id is null
