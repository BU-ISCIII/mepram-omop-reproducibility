with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_event_id as measurement_id, o.observation_id, o.observation_concept_id as cid
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bc)
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
),
cls as (
  select org.measurement_id, org.cid,
         case org.cid when 4011683 then 1 when 4209452 then 2 when 4149419 then 3
                      when 4198675 then 4 when 4321152 then 5
                      else case when org.cid in (select concept_id from ent) then 6 else 7 end
         end as k
  from org
),
pick as (
  select measurement_id, cid, k,
         row_number() over (partition by measurement_id order by k, cid) as rn
  from cls
),
mdro as (
  select distinct org.measurement_id
  from org
  join @cdm.observation f
    on f.obs_event_field_concept_id = 1147165
   and f.observation_event_id = org.observation_id
  where f.value_as_concept_id = 9191
)
select bc.measurement_id::bigint as isolate_id,
       bc.person_id,
       coalesce(p.cid, 0) as organism_concept_id,
       case coalesce(p.k, 7)
            when 1 then 'Escherichia coli'
            when 2 then 'Klebsiella pneumoniae'
            when 3 then 'Staphylococcus aureus'
            when 4 then 'Pseudomonas aeruginosa'
            when 5 then 'Streptococcus pneumoniae'
            when 6 then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when bc.measurement_id in (select measurement_id from mdro) then 1 else 0 end as mdro
from bc
left join pick p on p.measurement_id = bc.measurement_id and p.rn = 1
