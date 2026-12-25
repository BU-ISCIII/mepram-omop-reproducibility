with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id and s.person_id = m.person_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_event_id as measurement_id, o.observation_id
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from bc)
),
abx (phenotype, antibiotic) as (
  values (1, 'ampicillin'), (1, 'penicillin'), (1, 'penicillin g'), (1, 'penicillin v'),
         (2, 'methicillin'), (2, 'oxacillin'), (2, 'cloxacillin'),
         (3, 'vancomycin'),
         (4, 'amoxicillin+clavulanate'),
         (5, 'piperacillin+tazobactam'),
         (6, 'ceftriaxone'), (6, 'cefotaxime'),
         (7, 'cefepime'),
         (8, 'ceftazidime'),
         (9, 'ciprofloxacin'),
         (10, 'meropenem'),
         (11, 'ceftolozane+tazobactam'),
         (12, 'ceftazidime+avibactam')
)
select distinct org.measurement_id::bigint as isolate_id, abx.phenotype
from org
join @cdm.measurement r
  on r.meas_event_field_concept_id = 1147165
 and r.measurement_event_id = org.observation_id
join @cdm.concept c on c.concept_id = r.measurement_concept_id
join abx on abx.antibiotic = lower(split_part(c.concept_name, ' [', 1))
where r.value_as_concept_id = 45878594
  and c.vocabulary_id = 'LOINC'
  and c.concept_name like '%[Susceptibility]%'
