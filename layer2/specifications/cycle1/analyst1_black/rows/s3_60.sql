-- s3_60 Antibiotics < last 3 months (form 'Previous antibiotic treatment', item 89 filled): 21602795 ANTIINFECTIVES FOR SYSTEMIC USE (ATC J) + desc as drug_concept_id or drug_source_concept_id, except the ED empirical treatment (dated on the index date, with no visit or a visit starting on or after it); or as value of 1340204, 40770405 or 3021806 History of Medication use; records dated > index + 365 days excluded (E11, G2)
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
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
left join @cdm.visit_occurrence v on v.visit_occurrence_id = de.visit_occurrence_id
where (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
  and de.drug_exposure_start_date <= i.index_date + 365
  and not (de.drug_exposure_start_date = i.index_date
           and (v.visit_occurrence_id is null or v.visit_start_date >= i.index_date))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (1340204, 40770405, 3021806)
  and o.value_as_concept_id in (select concept_id from abx)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date <= i.index_date + 365
