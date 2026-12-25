-- s3_60 Antibiotics < last 3 months (form 'Previous antibiotic treatment', item 89 filled): any DRUG_EXPOSURE with visit_occurrence_id NULL (D1, P5; the empirical ED treatment carries the ED visit, D2) whose start date (item 88) is no later than index + 365 days (rows.csv); one row per ingredient (V3), persons counted
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= i.index_date + 365
