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
org as (
  select c.measurement_id, o.observation_id, o.observation_concept_id
  from cult c
  join @cdm.observation o
    on o.observation_event_id = c.measurement_id
   and o.person_id = c.person_id
  where o.obs_event_field_concept_id = 1147138
),
ent as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 4166716
),
cls as (
  select g.measurement_id, g.observation_concept_id,
         case when g.observation_concept_id = 4011683 then 1
              when g.observation_concept_id = 4209452 then 2
              when g.observation_concept_id = 4149419 then 3
              when g.observation_concept_id = 4198675 then 4
              when g.observation_concept_id = 4321152 then 5
              when g.observation_concept_id in (select concept_id from ent) then 6
              else 7 end as aet
  from org g
),
pick as (
  select measurement_id, observation_concept_id, aet,
         row_number() over (partition by measurement_id
                            order by aet, observation_concept_id) as rn
  from cls
),
mdro_iso as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation f
    on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id = 1147165
    and f.observation_concept_id = 37017134
    and f.value_as_concept_id = 9191
)
select c.measurement_id as isolate_id,
       c.person_id,
       coalesce(k.observation_concept_id, 0) as organism_concept_id,
       case coalesce(k.aet, 7)
            when 1 then 'Escherichia coli'
            when 2 then 'Klebsiella pneumoniae'
            when 3 then 'Staphylococcus aureus'
            when 4 then 'Pseudomonas aeruginosa'
            when 5 then 'Streptococcus pneumoniae'
            when 6 then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when md.measurement_id is not null then 1 else 0 end as mdro
from cult c
left join pick k on k.measurement_id = c.measurement_id and k.rn = 1
left join mdro_iso md on md.measurement_id = c.measurement_id
