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
rec as (
  select x.person_id, x.val,
         row_number() over (partition by x.person_id
                            order by abs(x.d - ed.index_date) nulls last, x.rid desc) as rn
  from (
    select m.person_id, m.value_as_number as val, m.measurement_date as d, m.measurement_id::bigint as rid
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 4314456, 4265453)
      and m.value_as_number is not null
      and coalesce(m.unit_concept_id, 0) in (0, 9448)
    union all
    select o.person_id, o.value_as_number, o.observation_date, o.observation_id::bigint
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 4314456, 4265453)
      and o.value_as_number is not null
      and coalesce(o.unit_concept_id, 0) in (0, 9448)
  ) x
  join ed on ed.person_id = x.person_id
),
calc as (
  select p.person_id,
         case when p.birth_datetime is not null
                then date_part('year', age(ed.index_date, p.birth_datetime::date))
              when p.month_of_birth is not null and p.day_of_birth is not null
                then date_part('year', age(ed.index_date,
                                           make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)))
              else date_part('year', ed.index_date) - p.year_of_birth
         end as age
  from @cdm.person p
  join ed on ed.person_id = p.person_id
)
select c.person_id, coalesce(r.val, c.age)::numeric as age
from calc c
left join rec r on r.person_id = c.person_id and r.rn = 1
