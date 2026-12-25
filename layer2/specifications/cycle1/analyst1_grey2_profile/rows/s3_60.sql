-- s3_60 Antibiotics < last 3 months (form 'Previous antibiotic treatment', item 89 filled): DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in 21602795 ANTIINFECTIVES FOR SYSTEMIC USE + desc and no visit_occurrence_id (the empirical ED antibiotic, item 92, is the record attached to the ED visit); records dated more than 365 days after the index date excluded (G2 revised; E10, E11)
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
),
abx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (21602795)
)
select distinct de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
  and de.visit_occurrence_id is null
  and de.drug_exposure_start_date <= i.index_date + 365
