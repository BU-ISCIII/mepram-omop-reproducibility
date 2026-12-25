with q as (
  select m.person_id, m.value_as_number as val,
         row_number() over (partition by m.person_id
                            order by case when m.measurement_concept_id = 1616732 then 1 else 2 end,
                                     m.measurement_date, m.measurement_id) as rn
  from @cdm.measurement m
  where m.measurement_concept_id in (1616732, 506600)
    and m.value_as_number is not null
)
select q.person_id
from q
where q.rn = 1
  and q.val >= 3
