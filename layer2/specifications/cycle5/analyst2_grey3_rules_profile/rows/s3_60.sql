with ed as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct de.person_id
from @cdm.drug_exposure de
join ed on ed.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= ed.index_date + 365
