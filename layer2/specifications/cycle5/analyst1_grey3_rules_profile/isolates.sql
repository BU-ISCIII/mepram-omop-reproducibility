/* Blood-culture isolates (revised, brief section 3, M1-M3, M5, M6, V2). One isolate per blood culture record with
   item 95 Yes = culture MEASUREMENT with value 9191 whose measurement_event_id (field 1147049) is a SPECIMEN 4001225.
   isolate_id = that measurement_id. Organism (item 97) = OBSERVATION with obs_event_field_concept_id 1147138 and
   observation_event_id = the culture (M2, 4259632 Organism when the record has no organism), lowest observation_id if a
   code gave several Maps to rows (V2). MDRO (item 98) = OBSERVATION 37017134 with value 9191, field 1147165,
   observation_event_id = the organism observation (M3). Aetiology per rows.csv: exact species, then desc(4166716
   Enterobacterales), else Other bacteria. No date or visit condition. */
with
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id = 4001225
),
orgobs as (
  select o.observation_id, o.observation_event_id as measurement_id, o.observation_concept_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select bc.measurement_id from bc)
),
org1 as (
  select distinct on (g.measurement_id) g.measurement_id, g.observation_concept_id
  from orgobs g
  order by g.measurement_id, g.observation_id
),
mdro_iso as (
  select distinct g.measurement_id
  from orgobs g
  join @cdm.observation f on f.observation_event_id = g.observation_id
  where f.obs_event_field_concept_id = 1147165
    and f.observation_concept_id = 37017134
    and f.value_as_concept_id = 9191
),
entero as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
)
select bc.measurement_id as isolate_id,
       bc.person_id,
       o.observation_concept_id as organism_concept_id,
       case when o.observation_concept_id = 4011683 then 'Escherichia coli'
            when o.observation_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when o.observation_concept_id = 4149419 then 'Staphylococcus aureus'
            when o.observation_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when o.observation_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when o.observation_concept_id in (select concept_id from entero) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from mdro_iso x where x.measurement_id = bc.measurement_id) then 1 else 0 end as mdro
from bc
left join org1 o on o.measurement_id = bc.measurement_id
