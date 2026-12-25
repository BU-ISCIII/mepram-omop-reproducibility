/* Blood-culture isolates (items 95, 97, 98), R2. Isolate = culture MEASUREMENT with value 9191 linked (1147049) to a SPECIMEN 4001225 (M1, M6), one per eCRF record (M2, G3); isolate_id = measurement_id. Organism = OBSERVATION linked by 1147138 (M2); several rows of one code (V2) are ranked by aetiology. MDRO = OBSERVATION linked to the organism by 1147165 with value 9191 (M3). Aetiology per rows.csv (exact species; desc 4166716 Enterobacterales) */
with
bc as (
  select m.measurement_id as isolate_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select b.isolate_id, o.observation_id, o.observation_concept_id as c
  from bc b
  join @cdm.observation o on o.observation_event_id = b.isolate_id and o.obs_event_field_concept_id = 1147138
),
entero as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716
),
rnk as (
  select g.isolate_id, g.c,
         case when g.c = 4011683 then 1 when g.c = 4209452 then 2 when g.c = 4149419 then 3
              when g.c = 4198675 then 4 when g.c = 4321152 then 5
              when g.c in (select concept_id from entero) then 6 else 7 end as r
  from org g
),
pick as (
  select distinct on (x.isolate_id) x.isolate_id, x.c, x.r
  from rnk x
  order by x.isolate_id, x.r, x.c
),
mdr as (
  select distinct g.isolate_id
  from org g
  join @cdm.observation f on f.observation_event_id = g.observation_id and f.obs_event_field_concept_id = 1147165
  where f.value_as_concept_id = 9191
)
select b.isolate_id,
       b.person_id,
       coalesce(p.c, 0) as organism_concept_id,
       case coalesce(p.r, 7) when 1 then 'Escherichia coli' when 2 then 'Klebsiella pneumoniae'
            when 3 then 'Staphylococcus aureus' when 4 then 'Pseudomonas aeruginosa'
            when 5 then 'Streptococcus pneumoniae' when 6 then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when b.isolate_id in (select isolate_id from mdr) then 1 else 0 end as mdro
from bc b
left join pick p on p.isolate_id = b.isolate_id
