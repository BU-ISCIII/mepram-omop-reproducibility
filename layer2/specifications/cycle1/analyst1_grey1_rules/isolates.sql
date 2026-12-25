-- isolates.sql (rev 3): blood culture = culture MEASUREMENT linked (1147049) to a SPECIMEN 4001225 (M6); isolate = such a culture with value 9191 (item 95 Yes, M1), one per eCRF record (M2), isolate_id = measurement_id; organism = OBSERVATION with obs_event_field_concept_id 1147138 on the culture (M2; 4259632 when none; best-ranked target when V2 gives several); mdro = OBSERVATION 1147165 on the organism with 9191 (M3); aetiology sets as spec_start G9
with bc as (
  select m.measurement_id::bigint as isolate_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id::bigint as observation_id, o.observation_event_id::bigint as isolate_id,
         o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select isolate_id from bc)
),
sp as (
  select ca.descendant_concept_id as concept_id,
         min(case ca.ancestor_concept_id when 4011683 then 1 when 4209452 then 2 when 4149419 then 3
                                         when 4198675 then 4 when 4321152 then 5 else 6 end) as rk
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152, 4166716)
  group by ca.descendant_concept_id
),
org1 as (
  select distinct on (g.isolate_id) g.isolate_id, g.observation_concept_id, coalesce(sp.rk, 7) as rk
  from org g
  left join sp on sp.concept_id = g.observation_concept_id
  order by g.isolate_id, coalesce(sp.rk, 7), g.observation_concept_id
),
mdro as (
  select distinct g.isolate_id
  from org g
  join @cdm.observation f on f.obs_event_field_concept_id = 1147165 and f.observation_event_id = g.observation_id
  where f.value_as_concept_id = 9191
)
select b.isolate_id,
       b.person_id,
       o.observation_concept_id as organism_concept_id,
       case coalesce(o.rk, 7)
         when 1 then 'Escherichia coli'
         when 2 then 'Klebsiella pneumoniae'
         when 3 then 'Staphylococcus aureus'
         when 4 then 'Pseudomonas aeruginosa'
         when 5 then 'Streptococcus pneumoniae'
         when 6 then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when b.isolate_id in (select isolate_id from mdro) then 1 else 0 end as mdro
from bc b
left join org1 o on o.isolate_id = b.isolate_id
