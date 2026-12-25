with idx as (
  select p.person_id, coalesce(v.d, op.d + 365) as index_date
  from @cdm.person p
  left join (select person_id, min(visit_start_date) as d from @cdm.visit_occurrence
             where visit_concept_id = 9203 group by person_id) v on v.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
)
select distinct de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= i.index_date + 365
