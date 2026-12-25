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
inv as (
  select 4322976 as concept_id
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4155973, 4004517)
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.value_as_concept_id in (select concept_id from inv)
        and o.observation_concept_id in (1340204, 4214956, 4215685, 3001062, 40770405,
                                         1340216, 1340217, 1340221, 1340223))
    or (o.observation_source_concept_id = 40573496
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown')))
union
select po.person_id
from @cdm.procedure_occurrence po
join idx i on i.person_id = po.person_id
where (po.procedure_concept_id in (select concept_id from inv)
       or po.procedure_source_concept_id = 40573496)
  and po.procedure_date between i.index_date - 31 and i.index_date
