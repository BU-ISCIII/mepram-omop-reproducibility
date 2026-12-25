with ix as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
)
select distinct de.person_id
from @cdm.drug_exposure de
join ix on ix.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= ix.index_date + 365
