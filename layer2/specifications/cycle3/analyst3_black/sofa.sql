with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
v as (
  select x.person_id, x.value_as_number, x.pref, abs(x.d - i.index_date) as dist
  from (
    select person_id, value_as_number, measurement_date as d,
           case measurement_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end as pref
    from @cdm.measurement
    where measurement_concept_id in (1616852, 36684937, 1616328) and value_as_number is not null
    union all
    select person_id, value_as_number, observation_date,
           case observation_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end
    from @cdm.observation
    where observation_concept_id in (1616852, 36684937, 1616328) and value_as_number is not null
  ) x
  join idx i on i.person_id = x.person_id
),
r as (
  select person_id, value_as_number,
         row_number() over (partition by person_id order by pref, dist nulls last, value_as_number desc) as rn
  from v
)
select person_id, value_as_number as value
from r
where rn = 1
