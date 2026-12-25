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
  select b.measurement_id, b.person_id, o.observation_id,
         coalesce(nullif(o.observation_concept_id, 0), o.observation_source_concept_id, 0) as organism
  from bc b
  join @cdm.observation o
    on o.observation_event_id = b.measurement_id
   and o.obs_event_field_concept_id = 1147138
   and o.person_id = b.person_id
),
cls as (
  select g.measurement_id, g.organism,
         case when g.organism = 4011683 then 1
              when g.organism = 4209452 then 2
              when g.organism = 4149419 then 3
              when g.organism = 4198675 then 4
              when g.organism = 4321152 then 5
              when g.organism in (select ca.descendant_concept_id
                                  from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 4166716) then 6
              else 7 end as k
  from org g
),
pick as (
  select c.measurement_id, c.organism, c.k,
         row_number() over (partition by c.measurement_id order by c.k, c.organism) as rn
  from cls c
),
mdr as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation f
    on f.observation_event_id = g.observation_id
   and f.obs_event_field_concept_id = 1147165
   and f.person_id = g.person_id
  where f.observation_concept_id = 37017134
    and f.value_as_concept_id = 9191
)
select b.measurement_id as isolate_id,
       b.person_id,
       coalesce(p.organism, 0) as organism_concept_id,
       case coalesce(p.k, 7)
         when 1 then 'Escherichia coli'
         when 2 then 'Klebsiella pneumoniae'
         when 3 then 'Staphylococcus aureus'
         when 4 then 'Pseudomonas aeruginosa'
         when 5 then 'Streptococcus pneumoniae'
         when 6 then 'Other Enterobacterales'
         else 'Other bacteria' end as aetiology,
       case when b.measurement_id in (select x.measurement_id from mdr x) then 1 else 0 end as mdro
from bc b
left join pick p on p.measurement_id = b.measurement_id and p.rn = 1
