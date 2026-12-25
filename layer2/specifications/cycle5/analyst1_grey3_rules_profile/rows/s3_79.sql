/* s3_79 Site of infection Urinary (item 45 = 4), revised: the site-of-infection CONDITION_OCCURRENCE, identified by
   condition_status_concept_id 32890 Admission diagnosis (S1: the only condition rows with a status, one per person),
   concept 81902 Urinary tract infectious disease. ext05: 12 concepts carry status 32890 and sum to 3855 persons. */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 81902
