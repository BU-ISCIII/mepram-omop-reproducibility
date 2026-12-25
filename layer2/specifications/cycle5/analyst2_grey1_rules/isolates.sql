with cult as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
),
org as (
  select o.observation_id, o.observation_event_id as mid, o.observation_concept_id as c,
    case when o.observation_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152) then 1
         when o.observation_concept_id in (select concept_id from ent) then 2
         when o.observation_concept_id in (0, 4259632) then 4
         else 3 end as rk
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from cult)
),
org1 as (
  select distinct on (g.mid) g.mid, g.c, g.rk
  from org g
  order by g.mid, g.rk, g.c
)
select k.measurement_id::bigint as isolate_id,
  k.person_id,
  coalesce(o1.c, 0) as organism_concept_id,
  case
    when o1.c = 4011683 then 'Escherichia coli'
    when o1.c = 4209452 then 'Klebsiella pneumoniae'
    when o1.c = 4149419 then 'Staphylococcus aureus'
    when o1.c = 4198675 then 'Pseudomonas aeruginosa'
    when o1.c = 4321152 then 'Streptococcus pneumoniae'
    when o1.rk = 2 then 'Other Enterobacterales'
    else 'Other bacteria'
  end as aetiology,
  case when exists (
    select 1 from org g
    join @cdm.observation f on f.observation_event_id = g.observation_id
    where g.mid = k.measurement_id
      and f.obs_event_field_concept_id = 1147165
      and f.value_as_concept_id = 9191
  ) then 1 else 0 end as mdro
from cult k
left join org1 o1 on o1.mid = k.measurement_id
