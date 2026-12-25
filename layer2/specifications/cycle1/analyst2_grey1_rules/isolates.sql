with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id in (1147049, 1147822)
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id,
         coalesce(o.observation_concept_id, 0) as organism
  from @cdm.observation o
  where o.obs_event_field_concept_id in (1147138, 1147729)
    and o.observation_event_id in (select measurement_id from bc)
),
orgk as (
  select g.measurement_id, g.organism,
         case when g.organism in (4011683, 4209452, 4149419, 4198675, 4321152) then 1
              when e.concept_id is not null then 2
              when g.organism not in (0, 4259632) then 3
              else 4 end as k
  from org g
  left join ent e on e.concept_id = g.organism
),
orgr as (
  select measurement_id, organism,
         row_number() over (partition by measurement_id order by k, organism) as rn
  from orgk
),
mdr as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id in (1147165, 1147762)
    and f.value_as_concept_id = 9191
)
select b.measurement_id as isolate_id,
       b.person_id,
       coalesce(r.organism, 0) as organism_concept_id,
       case when r.organism = 4011683 then 'Escherichia coli'
            when r.organism = 4209452 then 'Klebsiella pneumoniae'
            when r.organism = 4149419 then 'Staphylococcus aureus'
            when r.organism = 4198675 then 'Pseudomonas aeruginosa'
            when r.organism = 4321152 then 'Streptococcus pneumoniae'
            when r.organism in (select concept_id from ent) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when b.measurement_id in (select measurement_id from mdr) then 1 else 0 end as mdro
from bc b
left join orgr r on r.measurement_id = b.measurement_id and r.rn = 1
