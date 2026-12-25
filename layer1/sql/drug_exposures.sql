-- Drug exposures. Prior antibiotic treatments are loaded without a visit.
select person_id,
       drug_exposure_start_date,
       (visit_occurrence_id is null) as prior_to_visit
from @cdm.drug_exposure;
