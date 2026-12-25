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
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 196152, 195856, 435613, 441589, 435785,
                                4226263, 4283893, 372328)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (196236, 132797, 132736, 439727, 4291005, 4012113, 194984, 4280828)
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 201901
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from inf)
  and co.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from inf)
        and o.observation_date < i.index_date
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
    or (o.value_as_concept_id in (select concept_id from inf)
        and (o.observation_concept_id between 1340204 and 1340226
             or o.observation_concept_id in (4214956, 4215685, 3001062))))
