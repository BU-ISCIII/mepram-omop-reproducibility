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
org as (
  select b.measurement_id, b.person_id, o.observation_id
  from bc b
  join @cdm.observation o
    on o.observation_event_id = b.measurement_id
   and o.obs_event_field_concept_id = 1147138
   and o.person_id = b.person_id
),
ph as (
  select g.measurement_id,
         case r.measurement_concept_id
           when 3025242 then 1
           when 3009016 then 2
           when 3014271 then 3
           when 3035366 then 4
           when 3022324 then 5
           when 3025361 then 6
           when 3006072 then 7
           when 3024521 then 8
           when 3023143 then 9
           when 3009196 then 10
           when 43533627 then 11
           when 43533628 then 12
         end as phenotype
  from org g
  join @cdm.measurement r
    on r.measurement_event_id = g.observation_id
   and r.meas_event_field_concept_id = 1147165
   and r.person_id = g.person_id
  where r.value_as_concept_id = 45878594
)
select distinct measurement_id as isolate_id, phenotype
from ph
where phenotype is not null
