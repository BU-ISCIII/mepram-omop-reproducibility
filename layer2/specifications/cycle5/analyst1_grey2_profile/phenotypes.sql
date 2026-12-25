/* Resistance phenotypes (item 99) of the blood-culture isolates of isolates.sql (identical iso CTE): susceptibility MEASUREMENT whose measurement_event_id points (meas_event_field_concept_id 1147165 observation.observation_id) to the organism observation, mapped with the phenotype table, value not Susceptible/Intermediate/negative. Revised with ext02 (susceptibility rows point to the organism by 1147165, value 45878594 Resistant only); the observation branch and the multi-hop search are dropped (G5, G10 revised; E7, E8) */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
pos as (select unnest(array[9191, 45884084, 4126681, 4188539, 45877994, 4181412]) as concept_id),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632 and ca.descendant_concept_id not in (37017134, 4249826)
),
bctest as (
  select unnest(array[3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730, 3007827,
                      3006673, 3027759, 3024543, 3009171, 1470017, 1469621]) as concept_id
),
iso as (
  select 'O' || o.observation_id as isolate_id, o.observation_id::bigint as oid, o.person_id,
         o.observation_concept_id as organism_concept_id
  from @cdm.observation o
  join @cdm.measurement m on m.measurement_id = o.observation_event_id and m.person_id = o.person_id
  join idx on idx.person_id = m.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = m.visit_occurrence_id
  where o.obs_event_field_concept_id = 1147138
    and o.observation_concept_id in (select concept_id from org)
    and m.measurement_concept_id in (select concept_id from bctest)
    and m.value_as_concept_id in (select concept_id from pos)
    and (vo.visit_start_date >= idx.index_date
         or (m.visit_occurrence_id is null and m.measurement_date >= idx.index_date
             and not exists (select 1 from @cdm.measurement m2
                             where m2.person_id = m.person_id and m2.visit_occurrence_id is not null)))
),
phen as (
  select * from (values (3009403, 1), (3025242, 1), (3024831, 1), (3009016, 2), (3004705, 2), (3023852, 2),
                        (3014271, 3), (3035366, 4), (3022324, 5), (3025361, 6), (3027141, 6), (3006072, 7),
                        (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)) as p(concept_id, phenotype)
),
nores as (
  select concept_id from neg
  union select unnest(array[4038110, 36210475, 4307105, 45884178, 4043352, 45881795, 1472220])
)
select distinct i.isolate_id, p.phenotype
from iso i
join @cdm.measurement s on s.measurement_event_id = i.oid
                       and s.meas_event_field_concept_id = 1147165
                       and s.person_id = i.person_id
join phen p on p.concept_id = s.measurement_concept_id
where coalesce(s.value_as_concept_id, 0) not in (select concept_id from nores)
