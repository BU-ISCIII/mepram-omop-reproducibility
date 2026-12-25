/* s3_54 qSOFA = 0 (item 58): 1616732 LOINC 96791-9 Quick SOFA score, else 506600 SNOMED qSOFA; value_as_number (numeric source text if empty); one value per patient (G12) */
with
q as (
  select m.person_id, m.measurement_concept_id as c, m.measurement_date as d, m.measurement_id::bigint as id,
         coalesce(m.value_as_number::numeric,
                  case when m.value_source_value ~ '^\s*\d+(\.\d+)?\s*$' then trim(m.value_source_value)::numeric end) as val
  from @cdm.measurement m
  where m.measurement_concept_id in (1616732, 506600)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.observation_id::bigint,
         coalesce(o.value_as_number::numeric,
                  case when o.value_as_string ~ '^\s*\d+(\.\d+)?\s*$' then trim(o.value_as_string)::numeric end)
  from @cdm.observation o
  where o.observation_concept_id in (1616732, 506600)
),
q1 as (
  select distinct on (q.person_id) q.person_id, q.val
  from q
  where q.val is not null
  order by q.person_id, case when q.c = 1616732 then 1 else 2 end, q.d, q.id
)
select q1.person_id from q1 where q1.val = 0
