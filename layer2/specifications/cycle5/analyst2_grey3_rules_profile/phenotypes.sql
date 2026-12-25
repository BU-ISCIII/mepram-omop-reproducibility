with bcx as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bcx)
),
ph(code, concept_id) as (values
  (1, 3025242), (1, 3009403), (2, 3009016), (3, 3014271), (4, 3035366), (5, 3022324),
  (6, 3025361), (6, 3027141), (7, 3006072), (8, 3024521), (9, 3023143), (10, 3009196),
  (11, 43533627), (12, 43533628))
select distinct g.measurement_id::bigint as isolate_id, ph.code as phenotype
from org g
join @cdm.measurement t on t.measurement_event_id = g.observation_id
join ph on ph.concept_id = t.measurement_concept_id
where t.meas_event_field_concept_id = 1147165
  and t.value_as_concept_id = 45878594
