-- Concepts of the organisms isolated in blood cultures (observations whose
-- event field is measurement.measurement_id, 1147138).
select c.concept_id,
       c.concept_name,
       c.concept_code,
       c.vocabulary_id,
       c.standard_concept
from @cdm.concept c
where c.concept_id in (select distinct observation_concept_id
                       from @cdm.observation
                       where obs_event_field_concept_id = 1147138);
