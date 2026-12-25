with s as (
  select m.person_id, m.value_as_number as value,
         row_number() over (partition by m.person_id
                            order by case when m.measurement_concept_id in (1616852, 36684937) then 1 else 2 end,
                                     m.measurement_date, m.measurement_id) as rn
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328)
    and m.value_as_number is not null
)
select s.person_id, s.value
from s
where s.rn = 1
