with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4166716
),
org as (
  select o.observation_event_id as mid, o.observation_id, o.observation_concept_id as oc
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
),
pick as (
  select b.measurement_id, b.person_id, coalesce(g.oc, 0) as organism_concept_id,
         row_number() over (partition by b.measurement_id
                            order by case when g.oc in (4011683, 4209452, 4149419, 4198675, 4321152) then 0
                                          when e.concept_id is not null then 1
                                          when g.oc is not null then 2 else 3 end,
                                     g.oc) as rn
  from bc b
  left join org g on g.mid = b.measurement_id
  left join ent e on e.concept_id = g.oc
),
mdr as (
  select distinct g.mid
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id = 1147165
    and f.value_as_concept_id = 9191
)
select 'M' || p.measurement_id::text as isolate_id,
       p.person_id,
       p.organism_concept_id,
       case when p.organism_concept_id = 4011683 then 'Escherichia coli'
            when p.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when p.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when p.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when p.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when p.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when p.measurement_id in (select mid from mdr) then 1 else 0 end as mdro
from pick p
where p.rn = 1
