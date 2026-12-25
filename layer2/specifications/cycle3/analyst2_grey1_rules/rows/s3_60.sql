with idx as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
)
select distinct d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
where d.visit_occurrence_id is null
  and d.drug_exposure_start_date <= i.index_date + 365
