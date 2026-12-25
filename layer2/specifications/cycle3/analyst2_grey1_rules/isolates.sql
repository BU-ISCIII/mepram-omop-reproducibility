with bc as (
  select m.measurement_id as isolate_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s
    on s.specimen_id = m.measurement_event_id
   and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select b.isolate_id, o.observation_id, o.observation_concept_id
  from bc b
  join @cdm.observation o
    on o.observation_event_id = b.isolate_id
   and o.obs_event_field_concept_id = 1147138
   and o.person_id = b.person_id
),
ent as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
),
lab as (
  select g.isolate_id, g.observation_concept_id,
         case when g.observation_concept_id = 4011683 then 'Escherichia coli'
              when g.observation_concept_id = 4209452 then 'Klebsiella pneumoniae'
              when g.observation_concept_id = 4149419 then 'Staphylococcus aureus'
              when g.observation_concept_id = 4198675 then 'Pseudomonas aeruginosa'
              when g.observation_concept_id = 4321152 then 'Streptococcus pneumoniae'
              when g.observation_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
              else 'Other bacteria' end as aetiology
  from org g
),
pick as (
  select distinct on (l.isolate_id) l.isolate_id, l.observation_concept_id, l.aetiology
  from lab l
  order by l.isolate_id,
           case when l.aetiology = 'Other bacteria' then 3
                when l.aetiology = 'Other Enterobacterales' then 2
                else 1 end,
           case when l.observation_concept_id in (0, 4259632) then 1 else 0 end,
           l.observation_concept_id
),
flag as (
  select distinct g.isolate_id
  from org g
  join @cdm.observation f
    on f.observation_event_id = g.observation_id
   and f.obs_event_field_concept_id = 1147165
  where f.value_as_concept_id = 9191
)
select b.isolate_id,
       b.person_id,
       coalesce(p.observation_concept_id, 0) as organism_concept_id,
       coalesce(p.aetiology, 'Other bacteria') as aetiology,
       case when f.isolate_id is not null then 1 else 0 end as mdro
from bc b
left join pick p on p.isolate_id = b.isolate_id
left join flag f on f.isolate_id = b.isolate_id
