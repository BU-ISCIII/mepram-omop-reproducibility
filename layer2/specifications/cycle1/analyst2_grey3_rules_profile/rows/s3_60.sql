select distinct d.person_id
from @cdm.drug_exposure d
join @cdm.visit_occurrence v
  on v.person_id = d.person_id
 and v.visit_concept_id = 9203
where d.visit_occurrence_id is null
  and d.drug_exposure_start_date <= v.visit_start_date + 365
