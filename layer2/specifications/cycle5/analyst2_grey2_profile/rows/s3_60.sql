with ed as (
  select distinct on (v.person_id) v.person_id, v.visit_occurrence_id, v.visit_start_date as index_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
j as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 21602795)
select de.person_id
from @cdm.drug_exposure de
join ed on ed.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from j) or de.drug_source_concept_id in (select concept_id from j))
  and de.visit_occurrence_id is distinct from ed.visit_occurrence_id
  and de.drug_exposure_start_date <= ed.index_date + 365
