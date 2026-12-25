with ev as (
  select v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ev e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
cs as (
  select z.concept_id, min(z.pr) as pr
  from (
    select 1616852 as concept_id, 1 as pr
    union all select 36684937, 1
    union all select ca.descendant_concept_id, 1 from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (1616852, 36684937)
    union all select 1616328, 2
  ) z
  group by z.concept_id
),
v as (
  select m.person_id, m.measurement_date as d, m.measurement_id as rid, cs.pr,
         coalesce(m.value_as_number,
                  case when m.value_source_value ~ '^\s*[0-9]+([.,][0-9]+)?\s*$'
                       then replace(trim(m.value_source_value), ',', '.')::numeric end) as value
  from @cdm.measurement m join cs on cs.concept_id = m.measurement_concept_id
  union all
  select o.person_id, o.observation_date, o.observation_id, cs.pr,
         coalesce(o.value_as_number,
                  case when o.value_as_string ~ '^\s*[0-9]+([.,][0-9]+)?\s*$'
                       then replace(trim(o.value_as_string), ',', '.')::numeric end)
  from @cdm.observation o join cs on cs.concept_id = o.observation_concept_id
)
select x.person_id, x.value
from (
  select v.person_id, v.value,
         row_number() over (partition by v.person_id order by v.pr, abs(v.d - i.index_date), v.rid) as rn
  from v join idx i on i.person_id = v.person_id
  where v.value is not null
) x
where x.rn = 1
