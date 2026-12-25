with
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id,
         coalesce(nullif(o.observation_concept_id, 0), o.observation_source_concept_id) as organism_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select b.measurement_id from bc b)
),
entb as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716),
cls as (
  select g.measurement_id, g.organism_concept_id,
         case when g.organism_concept_id = 4011683 then 'Escherichia coli'
              when g.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
              when g.organism_concept_id = 4149419 then 'Staphylococcus aureus'
              when g.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
              when g.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
              when g.organism_concept_id in (select concept_id from entb) then 'Other Enterobacterales'
              else 'Other bacteria' end as aetiology
  from org g
),
pick as (
  select distinct on (c.measurement_id) c.measurement_id, c.organism_concept_id, c.aetiology
  from cls c
  order by c.measurement_id,
           case when c.aetiology = 'Other bacteria' then 3 when c.aetiology = 'Other Enterobacterales' then 2 else 1 end,
           case when c.organism_concept_id = 4259632 then 1 else 0 end,
           c.organism_concept_id
),
mdro as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation x on x.observation_event_id = g.observation_id
  where x.obs_event_field_concept_id = 1147165
    and x.observation_concept_id = 37017134
    and x.value_as_concept_id = 9191
)
select 'M' || b.measurement_id::text as isolate_id,
       b.person_id,
       p.organism_concept_id,
       coalesce(p.aetiology, 'Other bacteria') as aetiology,
       case when exists (select 1 from mdro d where d.measurement_id = b.measurement_id) then 1 else 0 end as mdro
from bc b
left join pick p on p.measurement_id = b.measurement_id
