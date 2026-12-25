-- s3_74 Permanent haemodialysis (item 66 Yes): 4120120 Hemodialysis, 46273700 Maintenance hemodialysis, 40480136 Dependence on hemodialysis + desc; 4019967 Dependence on renal dialysis (exact); procedure, device, observation, history of event (G4, G5)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4120120, 46273700, 40480136)
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 4019967
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs)
union
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 40770405)
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
