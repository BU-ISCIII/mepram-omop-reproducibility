with er as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
     or v.visit_concept_id in (9203, 262)
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from er e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                   where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
q as (
  select m.person_id, m.measurement_date as d, m.measurement_id as rid,
         case when m.measurement_concept_id = 506600
                or m.measurement_source_concept_id in (506600, 506601, 506602) then 1 else 2 end as pr,
         coalesce(m.value_as_number,
                  case when trim(m.value_source_value) ~ '^[0-9]+([.][0-9]+)?$'
                       then trim(m.value_source_value)::numeric end) as v
  from @cdm.measurement m
  where m.measurement_concept_id in (506600, 1616732)
     or m.measurement_source_concept_id in (506600, 506601, 506602, 1616732)
  union all
  select o.person_id, o.observation_date, o.observation_id,
         case when o.observation_concept_id = 506600
                or o.observation_source_concept_id in (506600, 506601, 506602) then 1 else 2 end,
         coalesce(o.value_as_number,
                  case when trim(o.value_as_string) ~ '^[0-9]+([.][0-9]+)?$'
                       then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (506600, 1616732)
     or o.observation_source_concept_id in (506600, 506601, 506602, 1616732)
),
r as (
  select q.person_id, q.v,
         row_number() over (partition by q.person_id
                            order by q.pr, abs(q.d - i.index_date), q.rid) as rn
  from q
  left join idx i on i.person_id = q.person_id
  where q.v between 0 and 3
)
select r.person_id from r where r.rn = 1 and r.v = 3
