with ch as (
  select m.person_id, m.value_as_number as value,
         row_number() over (partition by m.person_id
                            order by case when m.measurement_concept_id = 42538860 then 1 else 2 end,
                                     m.measurement_date, m.measurement_id) as rn
  from @cdm.measurement m
  where m.measurement_concept_id in (42538860, 715970)
    and m.value_as_number is not null
)
select ch.person_id, ch.value
from ch
where ch.rn = 1
