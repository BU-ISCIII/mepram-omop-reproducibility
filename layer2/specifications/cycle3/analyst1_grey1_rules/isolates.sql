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
ent as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
),
orgobs as (
  select c.measurement_id, o.observation_id,
         coalesce(nullif(o.observation_concept_id, 0), o.observation_source_concept_id, 0) as organism_concept_id
  from cult c
  join @cdm.observation o
    on o.obs_event_field_concept_id = 1147138
   and o.observation_event_id = c.measurement_id
   and o.person_id = c.person_id
),
orgcls as (
  select oo.measurement_id, oo.organism_concept_id,
         case when oo.organism_concept_id = 4011683 then 'Escherichia coli'
              when oo.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
              when oo.organism_concept_id = 4149419 then 'Staphylococcus aureus'
              when oo.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
              when oo.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
              when e.concept_id is not null then 'Other Enterobacterales'
              else 'Other bacteria' end as aetiology,
         case when oo.organism_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152) then 1
              when e.concept_id is not null then 2
              when oo.organism_concept_id not in (0, 4259632) then 3
              else 4 end as pri
  from orgobs oo
  left join ent e on e.concept_id = oo.organism_concept_id
),
org1 as (
  select x.measurement_id, x.organism_concept_id, x.aetiology
  from (
    select oc.measurement_id, oc.organism_concept_id, oc.aetiology,
           row_number() over (partition by oc.measurement_id
                              order by oc.pri, oc.organism_concept_id) as rn
    from orgcls oc
  ) x
  where x.rn = 1
),
flag as (
  select distinct oo.measurement_id
  from orgobs oo
  join @cdm.observation f
    on f.obs_event_field_concept_id = 1147165
   and f.observation_event_id = oo.observation_id
  where f.value_as_concept_id = 9191
)
select 'm' || cast(c.measurement_id as varchar) as isolate_id,
       c.person_id,
       coalesce(o1.organism_concept_id, 4259632) as organism_concept_id,
       coalesce(o1.aetiology, 'Other bacteria') as aetiology,
       case when fl.measurement_id is null then 0 else 1 end as mdro
from cult c
left join org1 o1 on o1.measurement_id = c.measurement_id
left join flag fl on fl.measurement_id = c.measurement_id
