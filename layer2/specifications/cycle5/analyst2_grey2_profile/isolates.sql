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
iso as (
  select 'O' || oo.obs_id::text as isolate_id, oo.person_id, oo.obs_id,
         oo.observation_concept_id as organism_concept_id
  from oo
  union all
  select 'M' || b.measurement_id::text, b.person_id, null::bigint, 0
  from bc b
  where not exists (select 1 from oo where oo.measurement_id = b.measurement_id)
),
mf as (
  select x.observation_event_id::bigint as obs_id
  from @cdm.observation x
  where x.observation_concept_id in (37017134, 45770553)
    and x.obs_event_field_concept_id in (1147165, 1147762)
    and x.value_as_concept_id in (9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508)
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
)
select i.isolate_id,
  i.person_id,
  i.organism_concept_id,
  case
    when i.organism_concept_id = 4011683 then 'Escherichia coli'
    when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
    when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
    when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
    when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
    when i.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
    else 'Other bacteria'
  end as aetiology,
  case when i.obs_id in (select obs_id from mf) then 1 else 0 end as mdro
from iso i
