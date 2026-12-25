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
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 21602795
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
  and de.drug_exposure_start_date <= i.index_date + 365
  and de.drug_exposure_start_date <> i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.value_as_concept_id in (select concept_id from abx)
  and (o.observation_concept_id between 1340204 and 1340226
       or o.observation_concept_id in (4214956, 4215685, 3001062, 40770405))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date <= i.index_date + 365
