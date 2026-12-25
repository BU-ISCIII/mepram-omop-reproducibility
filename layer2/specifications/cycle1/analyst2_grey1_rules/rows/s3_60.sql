with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
)
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where de.visit_occurrence_id is null
  and (de.drug_exposure_start_date is null or de.drug_exposure_start_date <= i.index_date + 365)
