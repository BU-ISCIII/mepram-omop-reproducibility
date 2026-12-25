with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
q as (
  select m.person_id, m.value_as_number as v, m.measurement_date as dt, m.measurement_id as rid
  from @cdm.measurement m
  where m.measurement_concept_id in (1616732, 506600)
  union all
  select o.person_id,
         coalesce(o.value_as_number, case when o.value_as_string ~ '^\s*[0-3](\.0+)?\s*$' then trim(o.value_as_string)::numeric end),
         o.observation_date, o.observation_id
  from @cdm.observation o
  where o.observation_concept_id in (1616732, 506600)
),
r as (
  select q.person_id, q.v,
         row_number() over (partition by q.person_id order by abs(q.dt - i.index_date), q.rid desc) as rn
  from q join idx i on i.person_id = q.person_id
  where q.v is not null and q.v >= 0 and q.v <= 3
)
select r.person_id from r where r.rn = 1 and round(r.v) = 3
