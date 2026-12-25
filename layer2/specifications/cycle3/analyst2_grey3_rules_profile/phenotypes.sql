with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
orgobs as (
  select o.observation_id, b.measurement_id
  from @cdm.observation o
  join bc b
    on b.measurement_id = o.observation_event_id
   and b.person_id = o.person_id
  where o.obs_event_field_concept_id = 1147138
),
ph(code, test_concept_id) as (values
  (1, 3025242), (2, 3009016), (3, 3014271), (4, 3035366), (5, 3022324), (6, 3025361),
  (7, 3006072), (8, 3024521), (9, 3023143), (10, 3009196), (11, 43533627), (12, 43533628))
select distinct g.measurement_id as isolate_id,
       p.code as phenotype
from orgobs g
join @cdm.measurement t
  on t.meas_event_field_concept_id = 1147165
 and t.measurement_event_id = g.observation_id
join ph p on p.test_concept_id = t.measurement_concept_id
where t.value_as_concept_id = 45878594
