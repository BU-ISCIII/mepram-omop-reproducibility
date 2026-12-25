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
         m.measurement_date as rdate,
         1 as src,
         case m.measurement_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end as cpri,
         coalesce(m.value_as_number,
                  case when trim(m.value_source_value) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(m.value_source_value)::numeric end) as v
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328)
  union all
  select o.person_id,
         o.observation_date,
         2,
         case o.observation_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end,
         coalesce(o.value_as_number,
                  case when trim(o.value_as_string) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (1616852, 36684937, 1616328)
)
select distinct on (r.person_id) r.person_id, r.v as value
from rec r
join idx i on i.person_id = r.person_id
where r.v is not null
order by r.person_id, abs(r.rdate - i.index_date), r.cpri, r.src
