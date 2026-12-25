with ed as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = v.visit_concept_id
  where ca.ancestor_concept_id in (9203, 262)
  group by v.person_id
),
av as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  group by v.person_id
),
obp as (
  select op.person_id, min(op.observation_period_start_date) as d
  from @cdm.observation_period op
  group by op.person_id
),
idx as (
  select p.person_id, coalesce(ed.d, av.d, obp.d) as index_date
  from @cdm.person p
  left join ed on ed.person_id = p.person_id
  left join av on av.person_id = p.person_id
  left join obp on obp.person_id = p.person_id
),
rec as (
  select o.person_id, o.value_as_number as v, o.observation_date as d
  from @cdm.observation o
  where o.observation_concept_id in (3022304, 3007191, 4314456) and o.value_as_number is not null
  union all
  select m.person_id, m.value_as_number, m.measurement_date
  from @cdm.measurement m
  where m.measurement_concept_id in (3022304, 3007191, 4314456) and m.value_as_number is not null
),
rec1 as (
  select distinct on (r.person_id) r.person_id, r.v
  from rec r
  join idx i on i.person_id = r.person_id
  order by r.person_id, abs(r.d - i.index_date), r.v desc
),
calc as (
  select p.person_id,
         date_part('year', age(i.index_date,
           coalesce(p.birth_datetime::date,
                    case when p.month_of_birth is null then make_date(p.year_of_birth, 7, 1)
                         else make_date(p.year_of_birth, p.month_of_birth, coalesce(p.day_of_birth, 15)) end)))::numeric as v
  from @cdm.person p
  join idx i on i.person_id = p.person_id
  where p.year_of_birth is not null and i.index_date is not null
)
select i.person_id, coalesce(r.v, c.v)::numeric as age
from idx i
left join rec1 r on r.person_id = i.person_id
left join calc c on c.person_id = i.person_id
where coalesce(r.v, c.v) is not null
