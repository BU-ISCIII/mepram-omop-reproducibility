/* Resistance phenotypes (revised, item 99, M4). MEASUREMENT of the LOINC [Susceptibility] test of the antibiotic that
   defines the phenotype, value 45878594 Resistant, meas_event_field_concept_id 1147165 and measurement_event_id = the
   organism observation of a blood-culture isolate. bc and orgobs are the same CTE text as in isolates.sql, and
   isolate_id = culture measurement_id. Phenotype map unchanged from spec_start. */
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
phen as (
  select * from (values (3009403, 1), (3025242, 1), (3024831, 1), (3009016, 2), (3004705, 2), (3023852, 2),
                        (3014271, 3), (3035366, 4), (3022324, 5), (3025361, 6), (3027141, 6), (3006072, 7),
                        (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)) as p(concept_id, phenotype)
)
select distinct g.measurement_id as isolate_id, p.phenotype
from orgobs g
join @cdm.measurement r on r.measurement_event_id = g.observation_id
join phen p on p.concept_id = r.measurement_concept_id
where r.meas_event_field_concept_id = 1147165
  and r.value_as_concept_id = 45878594
