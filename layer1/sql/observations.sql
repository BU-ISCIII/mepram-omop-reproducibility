-- Observations used by the rules:
--   1340204 History of event, 1340216 History of event within 1 month,
--   1340218 History of event within 1 year,
--   436222 Altered mental status, 4280828 Carrier of infectious organism,
--   37017134 Multidrug-resistant bacteria,
--   4012368 Increased frequency of urination (symptom pollakiuria, Observation domain),
-- plus every observation attached to another event (organism observations of
-- blood cultures, prior infections and colonisations).
select observation_id,
       person_id,
       observation_concept_id,
       value_as_concept_id,
       observation_date,
       observation_event_id,
       obs_event_field_concept_id,
       value_source_value
from @cdm.observation
where observation_concept_id in (1340204, 1340216, 1340218, 436222, 4280828, 37017134, 4012368)
   or obs_event_field_concept_id is not null;
