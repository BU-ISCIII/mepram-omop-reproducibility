with
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_event_id as measurement_id, o.observation_id, o.observation_concept_id
  from @cdm.observation o
  join bc on bc.measurement_id = o.observation_event_id and bc.person_id = o.person_id
  where o.obs_event_field_concept_id = 1147138
),
pick as (
  select distinct on (g.measurement_id) g.measurement_id, g.observation_concept_id
  from org g
  order by g.measurement_id, case when g.observation_concept_id in (0, 4259632) then 1 else 0 end, g.observation_concept_id
),
mdro as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id and f.obs_event_field_concept_id = 1147165
  where f.value_as_concept_id = 9191
),
entb as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716)
select b.measurement_id as isolate_id,
       b.person_id,
       p.observation_concept_id as organism_concept_id,
       case when p.observation_concept_id = 4011683 then 'Escherichia coli'
            when p.observation_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when p.observation_concept_id = 4149419 then 'Staphylococcus aureus'
            when p.observation_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when p.observation_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when p.observation_concept_id in (select concept_id from entb) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when x.measurement_id is not null then 1 else 0 end as mdro
from bc b
left join pick p on p.measurement_id = b.measurement_id
left join mdro x on x.measurement_id = b.measurement_id
