with ed as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = v.visit_concept_id
  where ca.ancestor_concept_id in (9203, 262)
  group by v.person_id
),
av as (select v.person_id, min(v.visit_start_date) as d from @cdm.visit_occurrence v group by v.person_id),
obp as (select op.person_id, min(op.observation_period_start_date) as d from @cdm.observation_period op group by op.person_id),
idx as (
  select p.person_id, coalesce(ed.d, av.d, obp.d) as index_date
  from @cdm.person p
  left join ed on ed.person_id = p.person_id
  left join av on av.person_id = p.person_id
  left join obp on obp.person_id = p.person_id
),
rec as (
  select m.person_id,
         1 as src,
         m.measurement_date as rdate,
         coalesce(m.value_as_number,
                  case when trim(m.value_source_value) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(m.value_source_value)::numeric end) as v
  from @cdm.measurement m
  where m.measurement_concept_id in (506600, 1616732)
  union all
  select o.person_id,
         2,
         o.observation_date,
         coalesce(o.value_as_number,
                  case when trim(o.value_as_string) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (506600, 1616732)
),
one as (
  select distinct on (r.person_id) r.person_id, r.v
  from rec r
  join idx i on i.person_id = r.person_id
  where r.v is not null
  order by r.person_id, abs(r.rdate - i.index_date), r.src, r.v desc
)
select one.person_id
from one
where one.v = 3
