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
  select x.person_id, x.val,
         row_number() over (partition by x.person_id
                            order by x.pri, abs(x.d - i.index_date) nulls last, x.id) as rn
  from (
    select m.person_id, m.value_as_number as val, m.measurement_date as d, m.measurement_id as id,
           case m.measurement_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end as pri
    from @cdm.measurement m
    where m.measurement_concept_id in (1616852, 36684937, 1616328) and m.value_as_number is not null
    union all
    select o.person_id, o.value_as_number, o.observation_date, o.observation_id,
           case o.observation_concept_id when 1616852 then 1 when 36684937 then 2 else 3 end
    from @cdm.observation o
    where o.observation_concept_id in (1616852, 36684937, 1616328) and o.value_as_number is not null
  ) x
  left join idx i on i.person_id = x.person_id
)
select person_id, val as value
from v
where rn = 1
