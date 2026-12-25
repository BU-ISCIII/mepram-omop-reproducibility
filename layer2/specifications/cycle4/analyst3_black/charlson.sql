with rec as (
  select m.person_id,
         case when m.measurement_concept_id = 42538860 then 1 else 2 end as cpri,
         1 as src,
         m.measurement_date as rdate,
         coalesce(m.value_as_number,
                  case when trim(m.value_source_value) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(m.value_source_value)::numeric end) as v
  from @cdm.measurement m
  where m.measurement_concept_id in (42538860, 715970)
  union all
  select o.person_id,
         case when o.observation_concept_id = 42538860 then 1 else 2 end,
         2,
         o.observation_date,
         coalesce(o.value_as_number,
                  case when trim(o.value_as_string) ~ '^-{0,1}[0-9]+([.][0-9]+){0,1}$'
                       then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (42538860, 715970)
)
select distinct on (r.person_id) r.person_id, r.v as value
from rec r
where r.v is not null
order by r.person_id, r.cpri, r.src, r.rdate desc
