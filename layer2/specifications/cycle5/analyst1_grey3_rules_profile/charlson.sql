/* Charlson comorbidity index (item 28): 42538860 Charlson Comorbidity Index, else 715970 Age-adjusted CCI; one value per patient (G12) */
with ch as (
  select m.person_id, m.measurement_concept_id as c, m.measurement_date as d, m.measurement_id::bigint as id,
         coalesce(m.value_as_number::numeric,
                  case when m.value_source_value ~ '^\s*-?\d+(\.\d+)?\s*$' then trim(m.value_source_value)::numeric end) as val
  from @cdm.measurement m
  where m.measurement_concept_id in (42538860, 715970)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.observation_id::bigint,
         coalesce(o.value_as_number::numeric,
                  case when o.value_as_string ~ '^\s*-?\d+(\.\d+)?\s*$' then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (42538860, 715970)
)
select distinct on (ch.person_id) ch.person_id, ch.val as value
from ch
where ch.val is not null
order by ch.person_id, case when ch.c = 42538860 then 1 else 2 end, ch.d, ch.id
