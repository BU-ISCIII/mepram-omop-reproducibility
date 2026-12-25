with
bc as (
  select m.measurement_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select b.measurement_id from bc b)
),
ph(concept_id, phenotype) as (
  values (3025242, 1), (3009403, 1), (3009016, 2), (3004705, 2), (3014271, 3), (3035366, 4), (3022324, 5),
         (3025361, 6), (3027141, 6), (3006072, 7), (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)
)
select distinct 'M' || g.measurement_id::text as isolate_id, ph.phenotype
from org g
join @cdm.measurement r on r.measurement_event_id = g.observation_id
join ph on ph.concept_id = r.measurement_concept_id
where r.meas_event_field_concept_id = 1147165
  and r.value_as_concept_id = 45878594
