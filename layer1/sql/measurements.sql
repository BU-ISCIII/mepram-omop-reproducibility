-- Measurements used by the rules:
--   every culture, the measurement whose event (field 1147049) is its specimen
--   (the blood cultures are those whose specimen is a blood specimen),
--   42538860 Charlson Comorbidity Index, 1616732 qSOFA, 1616852 SOFA Total Score,
-- plus the measurements attached to an observation (meas_event_field_concept_id
-- 1147165), among them the susceptibility measurements of the resistance
-- phenotypes, which hang from the organism observation.
select measurement_id,
       person_id,
       measurement_concept_id,
       value_as_number,
       value_as_concept_id,
       measurement_event_id,
       meas_event_field_concept_id
from @cdm.measurement
where measurement_concept_id in (42538860, 1616732, 1616852)
   or meas_event_field_concept_id in (1147049, 1147165);
