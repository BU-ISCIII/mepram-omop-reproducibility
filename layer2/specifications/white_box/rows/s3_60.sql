-- White box: Antibiotics < last 3 months
with idx as (select v.person_id, v.visit_start_date as index_date from @cdm.visit_occurrence v)
select d.person_id from @cdm.drug_exposure d join idx on idx.person_id = d.person_id
where d.visit_occurrence_id is null and d.drug_exposure_start_date <= idx.index_date + 365
