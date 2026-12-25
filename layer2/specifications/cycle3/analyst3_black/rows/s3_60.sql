with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
ev as (
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v
  join idx on idx.person_id = v.person_id
  where v.visit_start_date >= idx.index_date
),
lk as (
  select exists (select 1 from @cdm.drug_exposure where visit_occurrence_id is not null) as dlink
),
ab as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 21602795
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
)
select d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
where (d.drug_concept_id in (select concept_id from ab)
       or d.drug_source_concept_id in (select concept_id from ab))
  and d.drug_exposure_start_date <= i.index_date + 365
  and (d.drug_exposure_start_date < i.index_date
       or ((select dlink from lk)
           and (d.visit_occurrence_id is null
                or d.visit_occurrence_id not in (select visit_occurrence_id from ev))))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from ab)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date <= i.index_date + 365
