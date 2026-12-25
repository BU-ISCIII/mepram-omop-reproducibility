-- s3_61 Infection < last 12 months (form 'Previous infection', item 75 filled): condition in the infection set (432250 Infectious disease, 4328373 Pyrexia of unknown origin, 195588 Cystitis, 198199 Pyelonephritis, 195856 Cholangitis + desc, minus desc of 132797 Sepsis, 196236 Septic shock, 4291005 Viral hepatitis, 439727 HIV infection, 4267414 AIDS) that is not the index-episode site of infection (condition_status_concept_id not 32890 Admission diagnosis); no date restriction (G2 revised; E10, E11)
with inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 195588, 198199, 195856)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (132797, 196236, 4291005, 439727, 4267414)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from inf)
  and coalesce(co.condition_status_concept_id, 0) <> 32890
