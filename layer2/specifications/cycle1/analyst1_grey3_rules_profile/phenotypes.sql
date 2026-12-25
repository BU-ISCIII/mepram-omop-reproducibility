-- phenotypes.sql (revised): resistance phenotypes (item 99) of the isolates of isolates.sql (same isolate_id = measurement_id of the positive blood culture). A phenotype is a MEASUREMENT with meas_event_field_concept_id 1147165 whose measurement_event_id is the organism OBSERVATION of the isolate and whose value is 45878594 Resistant (M4), coded 1 to 12 by the LOINC hierarchy concept of its antibiotic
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
  select o.observation_id, o.observation_event_id as measurement_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bc)
),
phen(k, anc) as (
  values (1, 37042456), (1, 37074113), (1, 37052798), (2, 37025855), (2, 37060998), (3, 37042923),
         (4, 37038447), (5, 37055082), (6, 37050543), (6, 37030670), (7, 37022081), (8, 37061061),
         (9, 37048138), (10, 37070099), (11, 37071989), (12, 37075895)
),
phen_cs as (
  select p.k, ca.descendant_concept_id as concept_id
  from phen p
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = p.anc
),
res as (
  select m.measurement_event_id as organism_id, pc.k
  from @cdm.measurement m
  join phen_cs pc on pc.concept_id = m.measurement_concept_id
  where m.meas_event_field_concept_id = 1147165
    and m.value_as_concept_id = 45878594
)
select distinct g.measurement_id::bigint as isolate_id, r.k as phenotype
from org g
join res r on r.organism_id = g.observation_id
