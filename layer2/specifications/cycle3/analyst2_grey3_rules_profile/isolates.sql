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
orgobs as (
  select o.observation_id, b.measurement_id, o.observation_concept_id
  from @cdm.observation o
  join bc b
    on b.measurement_id = o.observation_event_id
   and b.person_id = o.person_id
  where o.obs_event_field_concept_id = 1147138
),
ent as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
),
org1 as (
  select distinct on (g.measurement_id) g.measurement_id, g.observation_concept_id
  from orgobs g
  order by g.measurement_id,
           case when g.observation_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152) then 0
                when g.observation_concept_id in (select concept_id from ent) then 1
                when g.observation_concept_id in (0, 4259632) then 3
                else 2 end,
           g.observation_concept_id
),
mdr as (
  select distinct g.measurement_id
  from orgobs g
  join @cdm.observation f
    on f.obs_event_field_concept_id = 1147165
   and f.observation_event_id = g.observation_id
  where f.observation_concept_id = 37017134
    and f.value_as_concept_id = 9191
)
select b.measurement_id as isolate_id,
       b.person_id,
       coalesce(o.observation_concept_id, 0) as organism_concept_id,
       case when o.observation_concept_id = 4011683 then 'Escherichia coli'
            when o.observation_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when o.observation_concept_id = 4149419 then 'Staphylococcus aureus'
            when o.observation_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when o.observation_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when o.observation_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when b.measurement_id in (select measurement_id from mdr) then 1 else 0 end as mdro
from bc b
left join org1 o on o.measurement_id = b.measurement_id
