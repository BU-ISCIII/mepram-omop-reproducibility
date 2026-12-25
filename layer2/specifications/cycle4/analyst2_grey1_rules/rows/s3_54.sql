with idx as (
  select p.person_id, coalesce(v.d, op.d + 365) as index_date
  from @cdm.person p
  left join (select person_id, min(visit_start_date) as d from @cdm.visit_occurrence
             where visit_concept_id = 9203 group by person_id) v on v.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
v as (
  select m.person_id, m.measurement_date as d, m.measurement_id as rid, m.value_as_number as val
  from @cdm.measurement m
  where m.measurement_concept_id in (506600, 1616732)
    and m.value_as_number is not null
),
q as (
  select v.person_id, v.val,
         row_number() over (partition by v.person_id order by abs(v.d - i.index_date), v.rid) as rn
  from v join idx i on i.person_id = v.person_id
)
select q.person_id from q where q.rn = 1 and round(q.val) = 0
