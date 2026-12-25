with ed as (
  select v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
rec as (
  select o.person_id, o.value_as_number as v, o.observation_date as dt, o.observation_id::bigint as id
  from @cdm.observation o
  where o.observation_concept_id in (3022304, 3007191, 4265453) and o.value_as_number between 0 and 120
  union all
  select m.person_id, m.value_as_number, m.measurement_date, m.measurement_id::bigint
  from @cdm.measurement m
  where m.measurement_concept_id in (3022304, 3007191, 4265453) and m.value_as_number between 0 and 120
),
recbest as (
  select person_id, v from (
    select r.person_id, r.v,
           row_number() over (partition by r.person_id order by abs(r.dt - i.index_date), r.id desc) as rn
    from rec r join idx i on i.person_id = r.person_id) z
  where rn = 1
),
calc as (
  select p.person_id,
         extract(year from age(i.index_date,
           coalesce(p.birth_datetime::date,
                    make_date(p.year_of_birth, case when p.month_of_birth between 1 and 12 then p.month_of_birth else 1 end, 1)
                    + (case when p.day_of_birth between 1 and 31 then p.day_of_birth - 1 else 0 end))))::numeric as v
  from @cdm.person p join idx i on i.person_id = p.person_id
)
select c.person_id, coalesce(r.v, c.v)::numeric as age
from calc c left join recbest r on r.person_id = c.person_id
