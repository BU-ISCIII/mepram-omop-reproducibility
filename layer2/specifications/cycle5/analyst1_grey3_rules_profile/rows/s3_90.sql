/* s3_90 Site of infection Obstetrics-gynaecological (item 45 = 11), revised: status 32890 (S1), concept 4193182 Female genital infection (ext05). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id = 4193182
