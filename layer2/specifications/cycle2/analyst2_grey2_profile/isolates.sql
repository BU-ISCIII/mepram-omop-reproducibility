with bcm as (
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
  select o.observation_id, o.observation_event_id as measurement_id, o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bcm)
),
iso as (
  select case when g.observation_id is null then 'M' || b.measurement_id::text
              else 'M' || b.measurement_id::text || '-O' || g.observation_id::text end as isolate_id,
         b.person_id,
         g.observation_id,
         coalesce(g.observation_concept_id, 0) as organism_concept_id
  from bcm b
  left join org g on g.measurement_id = b.measurement_id
),
ent as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 4166716
),
mdro as (
  select distinct f.observation_event_id as observation_id
  from @cdm.observation f
  where f.observation_concept_id = 37017134
    and f.obs_event_field_concept_id = 1147165
    and f.value_as_concept_id = 9191
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when i.observation_id in (select observation_id from mdro) then 1 else 0 end as mdro
from iso i
