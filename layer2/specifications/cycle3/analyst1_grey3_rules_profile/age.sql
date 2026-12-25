with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date, vo.visit_end_date,
         row_number() over (partition by vo.person_id
                            order by case when e.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join ed_vc e on e.concept_id = vo.visit_concept_id
),
op as (
  select op1.person_id, min(op1.observation_period_start_date) as op_start
  from @cdm.observation_period op1
  group by op1.person_id
),
ix as (
  select p.person_id,
         coalesce(v.visit_start_date, op.op_start) as index_date,
         v.visit_occurrence_id,
         v.visit_end_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
rec as (
  select x.person_id, x.age
  from (
    select o.person_id, o.value_as_number as age,
           row_number() over (partition by o.person_id
                              order by abs(o.observation_date - ix.index_date), o.observation_id) as rn
    from @cdm.observation o
    join ix on ix.person_id = o.person_id
    where o.observation_concept_id in (3022304, 3007191, 3023631)
      and o.value_as_number is not null
  ) x
  where x.rn = 1
),
calc as (
  select p.person_id,
         extract(year from age(ix.index_date,
                               coalesce(cast(p.birth_datetime as date),
                                        make_date(p.year_of_birth,
                                                  coalesce(p.month_of_birth, 1),
                                                  coalesce(p.day_of_birth, 1))))) as age
  from @cdm.person p
  join ix on ix.person_id = p.person_id
  where ix.index_date is not null
)
select c.person_id, cast(coalesce(r.age, c.age) as numeric) as age
from calc c
left join rec r on r.person_id = c.person_id
