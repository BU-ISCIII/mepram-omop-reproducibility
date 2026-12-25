with x as (
  select m.person_id, m.value_as_number as v, m.measurement_date as d, m.measurement_id::bigint as id,
         case m.measurement_concept_id when 36684937 then 1 when 1616852 then 2 else 3 end as pr
  from @cdm.measurement m
  where m.measurement_concept_id in (36684937, 1616852, 1616328)
    and m.value_as_number is not null
  union all
  select o.person_id, o.value_as_number, o.observation_date, o.observation_id::bigint,
         case o.observation_concept_id when 36684937 then 4 when 1616852 then 5 else 6 end
  from @cdm.observation o
  where o.observation_concept_id in (36684937, 1616852, 1616328)
    and o.value_as_number is not null
),
r as (
  select person_id, v, row_number() over (partition by person_id order by pr, d desc, id desc) as rn
  from x
)
select person_id, v as value
from r
where rn = 1
