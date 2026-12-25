with bcx as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id, o.observation_concept_id as concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bcx)
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
),
orgp as (
  select g.measurement_id, g.concept_id,
    case
      when g.concept_id = 4011683 then 1
      when g.concept_id = 4209452 then 2
      when g.concept_id = 4149419 then 3
      when g.concept_id = 4198675 then 4
      when g.concept_id = 4321152 then 5
      when g.concept_id in (select concept_id from ent) then 6
      else 7
    end as pri
  from org g
),
best as (
  select distinct on (measurement_id) measurement_id, concept_id, pri
  from orgp
  order by measurement_id, pri, concept_id
),
mdro as (
  select g.measurement_id
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id = 1147165
    and f.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id = 37017134)
    and f.value_as_concept_id = 9191
)
select b.measurement_id::bigint as isolate_id,
  b.person_id,
  coalesce(x.concept_id, 0) as organism_concept_id,
  case coalesce(x.pri, 7)
    when 1 then 'Escherichia coli'
    when 2 then 'Klebsiella pneumoniae'
    when 3 then 'Staphylococcus aureus'
    when 4 then 'Pseudomonas aeruginosa'
    when 5 then 'Streptococcus pneumoniae'
    when 6 then 'Other Enterobacterales'
    else 'Other bacteria'
  end as aetiology,
  case when b.measurement_id in (select measurement_id from mdro) then 1 else 0 end as mdro
from bcx b
left join best x on x.measurement_id = b.measurement_id
