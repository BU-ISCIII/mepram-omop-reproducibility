/* s3_60 Previous antibiotics (items 88-89): DRUG_EXPOSURE with drug_concept_id or drug_source_concept_id in desc(21602795 ATC J), start date <= index + 365, excluding the empirical ED antibiotic (item 92): a record whose visit starts on/after the index and that is dated on/after the index; if the person's drugs are never visit-linked, a record dated exactly on the index date. Plus history-of observations with an ATC J value (E4, E8, E10, E11) */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
abx as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 21602795
),
dr as (
  select d.person_id, d.drug_exposure_start_date as d, d.visit_occurrence_id as v,
         vo.visit_start_date as vs, i.index_date
  from @cdm.drug_exposure d
  join idx i on i.person_id = d.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = d.visit_occurrence_id
  where (d.drug_concept_id in (select concept_id from abx)
         or d.drug_source_concept_id in (select concept_id from abx))
    and d.drug_exposure_start_date <= i.index_date + 365
),
edl as (
  select distinct dr.person_id from dr
  where dr.v is not null and dr.vs >= dr.index_date and dr.d >= dr.index_date
)
select dr.person_id
from dr
where (dr.v is not null and not (dr.vs >= dr.index_date and dr.d >= dr.index_date))
   or (dr.v is null and (dr.person_id in (select person_id from edl) or dr.d <> dr.index_date))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (1340204, 4214956)
  and o.value_as_concept_id in (select concept_id from abx)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date <= i.index_date + 365
