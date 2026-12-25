with bspec as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  where m.value_as_concept_id in (9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508)
    and (m.measurement_concept_id in (3023368, 3005745, 3006673, 3027095, 3017348, 3017879, 3004730, 3007827,
                                      3027759, 3024543, 3049876, 3053320, 3009171, 1470017, 1469621)
         or (m.meas_event_field_concept_id in (1147049, 1147822)
             and m.measurement_event_id in (select specimen_id from bspec)))
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select x from (values (45770553), (37017134)) v(x)
),
oo as (
  select o.observation_id::bigint as obs_id, o.observation_concept_id, b.measurement_id, b.person_id
  from bc b
  join @cdm.observation o
    on o.observation_event_id = b.measurement_id
   and o.obs_event_field_concept_id in (1147138, 1147729)
   and o.person_id = b.person_id
  where o.observation_concept_id in (select concept_id from org)
     or o.observation_concept_id = 0
),
ph(code, anc) as (values (1, 37042456),(1, 37074113),(1, 37052798),(2, 37060998),(2, 37025855),(2, 37037161),
  (3, 37042923),(4, 37038447),(5, 37055082),(6, 37050543),(6, 37030670),(7, 37022081),(8, 37061061),
  (9, 37048138),(10, 37070099),(11, 37071989),(12, 37075895)),
phc as (
  select ph.code, ca.descendant_concept_id as concept_id
  from ph join @cdm.concept_ancestor ca on ca.ancestor_concept_id = ph.anc
)
select distinct 'O' || oo.obs_id::text as isolate_id, phc.code as phenotype
from oo
join @cdm.measurement p
  on p.measurement_event_id = oo.obs_id
 and p.meas_event_field_concept_id in (1147165, 1147762)
 and p.person_id = oo.person_id
join phc on phc.concept_id = p.measurement_concept_id
where p.value_as_concept_id in (45878594, 4148441)
