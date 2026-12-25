-- White box: Ambulatory invasive procedures < last month
select person_id from @cdm.observation where observation_concept_id = 1340216 and value_as_concept_id in (4004517)
