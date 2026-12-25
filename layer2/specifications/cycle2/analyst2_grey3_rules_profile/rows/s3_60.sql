with ed as (
  select person_id, min(visit_start_date) as index_date
  from @cdm.visit_occurrence
  where visit_concept_id = 9203
  group by person_id
)
select distinct d.person_id
from @cdm.drug_exposure d
join ed on ed.person_id = d.person_id
where d.visit_occurrence_id is null
  and d.drug_exposure_start_date <= ed.index_date + 365
