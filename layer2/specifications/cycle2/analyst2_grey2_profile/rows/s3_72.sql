with er as (
  select distinct descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id in (9203, 262)
),
vis as (
  select vo.person_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when er.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join er on er.concept_id = vo.visit_concept_id
),
ed as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join vis v on v.person_id = p.person_id and v.rn = 1
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
)
select o.person_id
from @cdm.observation o
join ed on ed.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from car)
       or (o.value_as_concept_id in (select concept_id from car)
           and o.observation_concept_id in (select concept_id from hat)))
  and o.observation_date between ed.index_date - 365 and ed.index_date
union
select c.person_id
from @cdm.condition_occurrence c
join ed on ed.person_id = c.person_id
where c.condition_concept_id in (select concept_id from car)
  and c.condition_start_date between ed.index_date - 365 and ed.index_date
