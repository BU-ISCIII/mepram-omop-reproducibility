select de.person_id
from @cdm.drug_exposure de
join @cdm.visit_occurrence v on v.person_id = de.person_id and v.visit_concept_id = 9203
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= v.visit_start_date + 365
