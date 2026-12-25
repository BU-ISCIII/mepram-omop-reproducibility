with cult as (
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
  select c.measurement_id, o.observation_id
  from cult c
  join @cdm.observation o
    on o.obs_event_field_concept_id = 1147138
   and o.observation_event_id = c.measurement_id
   and o.person_id = c.person_id
),
ph(phenotype, concept_id) as (
  values (1, 3009403), (1, 3025242), (1, 3024831),
         (2, 3009016), (2, 3004705),
         (3, 3014271),
         (4, 3035366),
         (5, 3022324),
         (6, 3025361), (6, 3027141),
         (7, 3006072),
         (8, 3024521),
         (9, 3023143),
         (10, 3009196),
         (11, 43533627),
         (12, 43533628)
)
select distinct 'm' || cast(oo.measurement_id as varchar) as isolate_id,
       ph.phenotype
from orgobs oo
join @cdm.measurement pm
  on pm.meas_event_field_concept_id = 1147165
 and pm.measurement_event_id = oo.observation_id
join ph on ph.concept_id = pm.measurement_concept_id
where pm.value_as_concept_id = 45878594
