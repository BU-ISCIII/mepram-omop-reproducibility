/* s3_60 Antibiotics in the last 3 months (items 88-89), revised: DRUG_EXPOSURE with visit_occurrence_id NULL (D1, P5:
   previous treatments have no visit, the empirical ED treatment carries the ED visit, D2), start date (item 88) no later
   than index + 365 days, no other date limit (rows.csv, E11). D1: a record without antimicrobial is not loaded, so every
   such row has item 89 filled and no drug-class filter is needed (ext05: each antibiotic split by visit). */
with
idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
where d.visit_occurrence_id is null
  and d.drug_exposure_start_date <= i.index_date + 365
