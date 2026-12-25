-- isolates.sql (revised): one isolate per blood culture record with item 95 Yes = culture MEASUREMENT linked by meas_event_field_concept_id 1147049 to a SPECIMEN of 4001225 Blood specimen + desc with value 9191 Positive (M1, M6), isolate_id = measurement_id, organism = OBSERVATION linked by obs_event_field_concept_id 1147138 (M2), one per culture (V2: named species first), mdro = OBSERVATION 37017134 + desc with value 9191 linked to the organism by 1147165 (M3), aetiology per rows.csv s4_02 to s4_08
with blood_spec as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join blood_spec b on b.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id, o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bc)
),
sp as (
  select ca.ancestor_concept_id as sp_id, ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152, 4166716)
),
org_cat as (
  select g.measurement_id, g.observation_concept_id,
         case
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4011683) then 1
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4209452) then 2
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4149419) then 3
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4198675) then 4
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4321152) then 5
           when g.observation_concept_id in (select concept_id from sp where sp_id = 4166716) then 6
           else 7
         end as cat
  from org g
),
pick as (
  select distinct on (c.measurement_id) c.measurement_id, c.observation_concept_id, c.cat
  from org_cat c
  order by c.measurement_id, c.cat, c.observation_concept_id
),
mdro_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 37017134
),
iso_mdro as (
  select distinct g.measurement_id
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id = 1147165
    and f.observation_concept_id in (select concept_id from mdro_cs)
    and f.value_as_concept_id = 9191
)
select b.measurement_id::bigint as isolate_id,
       b.person_id,
       p.observation_concept_id as organism_concept_id,
       case coalesce(p.cat, 7)
         when 1 then 'Escherichia coli'
         when 2 then 'Klebsiella pneumoniae'
         when 3 then 'Staphylococcus aureus'
         when 4 then 'Pseudomonas aeruginosa'
         when 5 then 'Streptococcus pneumoniae'
         when 6 then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when md.measurement_id is not null then 1 else 0 end as mdro
from bc b
left join pick p on p.measurement_id = b.measurement_id
left join iso_mdro md on md.measurement_id = b.measurement_id
