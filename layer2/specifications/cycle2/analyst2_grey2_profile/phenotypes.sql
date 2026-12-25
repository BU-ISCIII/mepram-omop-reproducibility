with bcm as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id, o.person_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bcm)
),
iso as (
  select 'M' || b.measurement_id::text || '-O' || g.observation_id::text as isolate_id,
         g.observation_id,
         b.person_id
  from bcm b
  join org g on g.measurement_id = b.measurement_id
),
ph (concept_id, phenotype) as (
  values (3025242, 1), (3009016, 2), (3014271, 3), (3035366, 4), (3022324, 5), (3025361, 6),
         (3006072, 7), (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)
)
select distinct i.isolate_id, ph.phenotype
from iso i
join @cdm.measurement sm
  on sm.measurement_event_id = i.observation_id
 and sm.meas_event_field_concept_id = 1147165
 and sm.person_id = i.person_id
join ph on ph.concept_id = sm.measurement_concept_id
where sm.value_as_concept_id = 45878594
