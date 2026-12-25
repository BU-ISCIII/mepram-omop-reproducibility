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
v as (
  select m.person_id, m.measurement_concept_id as c, m.measurement_date as d,
         m.measurement_id::bigint as rid,
         coalesce(m.value_as_number,
                  case when m.value_source_value ~ '^\s*[0-9]+([.,][0-9]+)?\s*$'
                       then replace(trim(m.value_source_value), ',', '.')::numeric end) as val
  from @cdm.measurement m
  where m.measurement_concept_id in (42538860, 715970)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.observation_id::bigint,
         coalesce(o.value_as_number,
                  case when o.value_as_string ~ '^\s*[0-9]+([.,][0-9]+)?\s*$'
                       then replace(trim(o.value_as_string), ',', '.')::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (42538860, 715970)
)
select person_id, value
from (
  select v.person_id, v.val as value,
         row_number() over (partition by v.person_id
                            order by case when v.c = 42538860 then 0 else 1 end,
                                     abs(v.d - i.index_date), v.rid) as rn
  from v join idx i on i.person_id = v.person_id
  where v.val is not null
) z
where rn = 1
