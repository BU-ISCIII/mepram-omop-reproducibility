with bc as (
  select m.measurement_id::bigint as measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
orgobs as (
  select o.observation_event_id::bigint as measurement_id,
         o.observation_id::bigint as observation_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select b.measurement_id from bc b)
),
ph as (
  select t.concept_id, t.phenotype
  from (values (3025242, 1), (3009016, 2), (3014271, 3), (3035366, 4),
               (3022324, 5), (3025361, 6), (3006072, 7), (3024521, 8),
               (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)) as t(concept_id, phenotype)
)
select distinct g.measurement_id as isolate_id, p.phenotype
from orgobs g
join @cdm.measurement s
  on s.measurement_event_id = g.observation_id
 and s.meas_event_field_concept_id = 1147165
join ph p on p.concept_id = s.measurement_concept_id
where s.value_as_concept_id = 45878594
