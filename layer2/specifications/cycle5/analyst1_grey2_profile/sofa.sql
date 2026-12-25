/* SOFA score (item 48): LOINC 96790-1 SOFA Total Score, else SNOMED 36684937, else LOINC 96789-3; one value per patient (G12) */
with s as (
  select m.person_id, m.measurement_concept_id as c, m.measurement_date as d, m.measurement_id::bigint as id,
         coalesce(m.value_as_number::numeric,
                  case when m.value_source_value ~ '^\s*\d+(\.\d+)?\s*$' then trim(m.value_source_value)::numeric end) as val
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.observation_id::bigint,
         coalesce(o.value_as_number::numeric,
                  case when o.value_as_string ~ '^\s*\d+(\.\d+)?\s*$' then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (1616852, 36684937, 1616328)
)
select distinct on (s.person_id) s.person_id, s.val as value
from s
where s.val is not null
order by s.person_id, case s.c when 1616852 then 1 when 36684937 then 2 else 3 end, s.d, s.id
