with er as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
     or v.visit_concept_id in (9203, 262)
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from er e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                   where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
epv as (
  select e.visit_occurrence_id from er e
  union
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v
  join idx i on i.person_id = v.person_id
  where v.visit_start_date >= i.index_date
),
abx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 21602795
),
hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select unnest(array[1340204, 4214956, 4215685, 4058419, 3002660])
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
linked as (
  select 1 as ok
  from @cdm.drug_exposure d2
  where d2.visit_occurrence_id in (select visit_occurrence_id from epv)
    and (d2.drug_concept_id in (select concept_id from abx)
         or d2.drug_source_concept_id in (select concept_id from abx))
  limit 1
)
select d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
where (d.drug_concept_id in (select concept_id from abx)
       or d.drug_source_concept_id in (select concept_id from abx))
  and d.drug_exposure_start_date <= i.index_date + 365
  and (d.drug_exposure_start_date < i.index_date
       or (d.visit_occurrence_id is null and exists (select 1 from linked)))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from abx)
  and o.observation_date <= i.index_date + 365
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
