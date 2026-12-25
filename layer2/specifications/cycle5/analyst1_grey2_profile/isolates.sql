/* Blood-culture isolates of the ED episode (items 95, 97, 98); aetiology per rows.csv. Isolate = organism OBSERVATION (observation_concept_id in desc(4259632 Organism) minus 37017134, 4249826) whose observation_event_id points (obs_event_field_concept_id 1147138 measurement.measurement_id) to a blood-culture MEASUREMENT (bctest) with a positive value recorded in the ED episode (same rule as bc_positive in cohort.sql). MDRO (item 98) = a Multidrug-resistant bacteria OBSERVATION (desc 37017134) whose observation_event_id points (1147165 observation.observation_id) to the organism, with a positive value. Revised from the multi-hop link search of spec_start with ext02 (organism to culture 1147138, culture to blood specimen 1147049, MDRO flag to every organism 1147165, values 9191/9189 only); the phenotype-implies-MDRO derivation is dropped (G3, G10, G11 revised; E7, E8, E9) */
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
entero as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716
),
mdr as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37017134
  union select 37017134
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select concept_id from entero) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from @cdm.observation f
                         where f.observation_event_id = i.oid
                           and f.obs_event_field_concept_id = 1147165
                           and f.person_id = i.person_id
                           and f.observation_concept_id in (select concept_id from mdr)
                           and f.value_as_concept_id in (select concept_id from pos))
            then 1 else 0 end as mdro
from iso i
