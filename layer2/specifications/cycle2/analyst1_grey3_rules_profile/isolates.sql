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
         o.observation_id::bigint as observation_id,
         o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select b.measurement_id from bc b)
),
iso as (
  select b.measurement_id as isolate_id,
         b.person_id,
         coalesce((select min(g.observation_concept_id)
                   from orgobs g
                   where g.measurement_id = b.measurement_id), 0) as organism_concept_id
  from bc b
),
ent as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
  union select 4166716
),
mdro_iso as (
  select distinct g.measurement_id
  from orgobs g
  join @cdm.observation f
    on f.observation_event_id = g.observation_id
   and f.obs_event_field_concept_id = 1147165
  where f.observation_concept_id = 37017134
    and f.value_as_concept_id = 9191
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case
         when i.organism_concept_id = 4011683 then 'Escherichia coli'
         when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
         when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
         when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
         when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
         when i.organism_concept_id in (select e.concept_id from ent e) then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when i.isolate_id in (select d.measurement_id from mdro_iso d) then 1 else 0 end as mdro
from iso i
