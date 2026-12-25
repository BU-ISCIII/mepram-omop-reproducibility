with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
                      and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
orgobs as (
  select o.observation_id, o.observation_event_id as measurement_id
  from @cdm.observation o
  join bc b on b.measurement_id = o.observation_event_id
           and b.person_id = o.person_id
  where o.obs_event_field_concept_id = 1147138
),
ph (phenotype, concept_id) as (
  values (1, 3009403), (1, 3025242), (1, 3024831), (2, 3009016), (2, 3004705), (2, 3023852),
         (3, 3014271), (4, 3035366), (5, 3022324), (6, 3025361), (6, 3027141), (7, 3006072),
         (8, 3024521), (9, 3023143), (10, 3009196), (11, 43533627), (12, 43533628)
)
select distinct 'M' || g.measurement_id::text as isolate_id,
       p.phenotype
from orgobs g
join @cdm.measurement r on r.measurement_event_id = g.observation_id
join ph p on p.concept_id = r.measurement_concept_id
where r.meas_event_field_concept_id = 1147165
  and r.value_as_concept_id in (45878594, 4148441)
