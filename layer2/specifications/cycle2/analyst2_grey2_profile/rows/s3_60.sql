with ed as (
  select vo.person_id, min(vo.visit_start_date) as index_date
  from @cdm.visit_occurrence vo
  where vo.visit_concept_id = 9203
  group by vo.person_id
),
abx as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 21602795
)
select distinct de.person_id
from @cdm.drug_exposure de
join ed on ed.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= ed.index_date + 365
  and (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
