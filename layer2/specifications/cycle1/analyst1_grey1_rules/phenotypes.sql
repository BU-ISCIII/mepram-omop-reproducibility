-- phenotypes.sql (rev 3): isolates as isolates.sql (same isolate_id); phenotype = MEASUREMENT linked (meas_event_field_concept_id 1147165) to an organism OBSERVATION of the isolate (M4; loaded only when MDRO = Yes), test classified by the spec_start G10 LOINC groups plus the explicit "<antibiotic> [Susceptibility]" tests; any result except susceptible, intermediate or negative (M4 gives 45878594 Resistant)
with bc as (
  select m.measurement_id::bigint as isolate_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id::bigint as observation_id, o.observation_event_id::bigint as isolate_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select isolate_id from bc)
),
phen(k, anc) as (
  values (1, 37042456), (1, 37074113), (1, 37052798), (2, 37025855), (2, 37060998), (3, 37042923),
         (4, 37038447), (5, 37055082), (6, 37050543), (6, 37030670), (7, 37022081), (8, 37061061),
         (9, 37048138), (10, 37070099), (11, 37071989), (12, 37075895)
),
sus(k, concept_id) as (
  values (1, 3009403), (1, 3025242), (1, 3024831), (2, 3004705), (2, 3009016), (3, 3014271),
         (4, 3035366), (5, 3022324), (6, 3025361), (6, 3027141), (7, 3006072), (8, 3024521),
         (9, 3023143), (10, 3009196), (11, 43533627), (12, 43533628)
),
phen_cs as (
  select p.k, ca.descendant_concept_id as concept_id
  from phen p
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = p.anc
  union
  select k, concept_id from sus
)
select distinct g.isolate_id, pc.k as phenotype
from org g
join @cdm.measurement r on r.meas_event_field_concept_id = 1147165 and r.measurement_event_id = g.observation_id
join phen_cs pc on pc.concept_id = r.measurement_concept_id
where coalesce(r.value_as_concept_id, 0) not in (4038110, 36210475, 4043352, 9189, 45878583)
