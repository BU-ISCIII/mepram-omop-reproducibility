/* Resistance phenotypes (item 99) of the isolates of isolates.sql (same bc/org CTEs; isolate_id = culture measurement_id). M4: LOINC "<antibiotic> [Susceptibility]" MEASUREMENT, value 45878594 Resistant, linked to the organism OBSERVATION by 1147165 / measurement_event_id. Test -> phenotype map as spec_start, plus Penicillin V for phenotype 1 */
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
phen as (
  select * from (values (3009403, 1), (3025242, 1), (3024831, 1), (3025125, 1), (3009016, 2), (3004705, 2),
                        (3023852, 2), (3014271, 3), (3035366, 4), (3022324, 5), (3025361, 6), (3027141, 6),
                        (3006072, 7), (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11),
                        (43533628, 12)) as p(concept_id, phenotype)
)
select distinct g.isolate_id, p.phenotype
from org g
join @cdm.measurement r on r.measurement_event_id = g.observation_id and r.meas_event_field_concept_id = 1147165
join phen p on p.concept_id = r.measurement_concept_id
where r.value_as_concept_id = 45878594
