/* s3_60 Previous antibiotics (items 88-89). D1/P5: previous treatments are DRUG_EXPOSURE rows without visit (one per ingredient, V3); the empirical ED treatment has the ED visit (D2). Row rule (E11): start date <= index + 365 */
with
idx as (
  select p.person_id,
         coalesce((select min(v.visit_start_date) from @cdm.visit_occurrence v
                    where v.person_id = p.person_id and v.visit_concept_id = 9203),
                  (select min(op.observation_period_start_date) + 365 from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
)
select distinct d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
where d.visit_occurrence_id is null
  and d.drug_exposure_start_date <= i.index_date + 365
