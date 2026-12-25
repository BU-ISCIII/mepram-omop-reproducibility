-- Links of type 44818768 (Has causative agent): from a prior infection
-- (domain 19, condition_occurrence) or a colonisation (domain 27, observation)
-- to its organism observation (domain 27).
select domain_concept_id_1,
       fact_id_1,
       domain_concept_id_2,
       fact_id_2
from @cdm.fact_relationship
where relationship_concept_id = 44818768;
