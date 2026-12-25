with bspec as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4001225
),
pos (concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438), (4188539), (45877994),
         (36032835), (44803518), (4135944), (45879152)
),
iso as (
  select m.measurement_id::bigint as mid
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id in (select concept_id from bspec)
    and m.value_as_concept_id in (select concept_id from pos)
),
lo as (
  select o.observation_id::bigint as oid, o.observation_event_id::bigint as mid
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
),
ph (phenotype, concept_id) as (
  values (1, 3009403), (1, 3025242), (1, 3024831), (2, 3009016), (2, 3004705), (2, 3023852),
         (3, 3014271), (4, 3035366), (5, 3022324), (6, 3025361), (6, 3027141), (7, 3006072),
         (8, 3024521), (9, 3023143), (10, 3009196), (11, 43533627), (12, 43533628)
),
res as (
  select lo.mid, m.measurement_concept_id as c
  from @cdm.measurement m
  join lo on lo.oid = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147165
    and m.value_as_concept_id in (45878594, 4148441)
  union
  select m.measurement_event_id::bigint, m.measurement_concept_id
  from @cdm.measurement m
  where m.meas_event_field_concept_id = 1147138
    and m.value_as_concept_id in (45878594, 4148441)
)
select distinct 'M' || i.mid::text as isolate_id, p.phenotype
from iso i
join res r on r.mid = i.mid
join ph p on p.concept_id = r.c
