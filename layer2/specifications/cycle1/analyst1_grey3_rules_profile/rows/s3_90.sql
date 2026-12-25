-- s3_90 Site of infection Obstetrics-gynaecological (item 45 = 11), revised: CONDITION_OCCURRENCE with condition_status_concept_id 32890 (S1) and concept in 4193182 Female genital infection, 4129391 Female genital tract infection, 433823 Infectious disease in mother complicating pregnancy, childbirth AND/OR puerperium + desc
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193182, 4129391, 433823)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
