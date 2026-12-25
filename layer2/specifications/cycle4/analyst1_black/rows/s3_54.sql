with
ix as (
  select p.person_id, v.visit_occurrence_id as ed_visit_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262)
                    or vo.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
                  then 0 else 1 end, vo.visit_start_date, vo.visit_occurrence_id
    limit 1) v on true
  left join (select person_id, min(observation_period_start_date) as op_start from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
q as (
  select m.person_id, m.measurement_date as d, m.value_as_number as v,
         case when m.measurement_concept_id in (506600, 1616732) then 0 else 1 end as pref
  from @cdm.measurement m
  where m.measurement_concept_id in (506600, 1616732) or m.measurement_source_concept_id in (506600, 506601, 506602, 1616732)
  union all
  select o.person_id, o.observation_date,
         coalesce(o.value_as_number, case when trim(o.value_as_string) ~ '^[0-9]+([.][0-9]+)?$' then trim(o.value_as_string)::numeric end),
         case when o.observation_concept_id in (506600, 1616732) then 0 else 1 end
  from @cdm.observation o
  where o.observation_concept_id in (506600, 1616732) or o.observation_source_concept_id in (506600, 506601, 506602, 1616732)
),
r as (
  select q.person_id, q.v,
         row_number() over (partition by q.person_id order by abs(q.d - ix.index_date), q.pref, q.d desc, q.v desc) as rn
  from q join ix on ix.person_id = q.person_id
  where q.v is not null and q.v >= 0 and q.v <= 3 and q.v = round(q.v)
)
select r.person_id from r where r.rn = 1 and r.v = 0
