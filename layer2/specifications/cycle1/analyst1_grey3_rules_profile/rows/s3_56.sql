-- s3_56 qSOFA = 2 (item 58): one qSOFA per patient from 1616732 Quick SOFA score or 506600 qSOFA (value_as_number 0 to 3, MEASUREMENT or OBSERVATION); record closest to the index date, then highest value (G13)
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
q as (
  select m.person_id, m.measurement_date as d, m.value_as_number as v
  from @cdm.measurement m
  where m.measurement_concept_id in (1616732, 506600)
    and m.value_as_number between 0 and 3
  union all
  select o.person_id, o.observation_date, o.value_as_number
  from @cdm.observation o
  where o.observation_concept_id in (1616732, 506600)
    and o.value_as_number between 0 and 3
),
q1 as (
  select distinct on (q.person_id) q.person_id, q.v
  from q
  join idx i on i.person_id = q.person_id
  order by q.person_id, abs(q.d - i.index_date), q.v desc
)
select q1.person_id
from q1
where q1.v = 2
