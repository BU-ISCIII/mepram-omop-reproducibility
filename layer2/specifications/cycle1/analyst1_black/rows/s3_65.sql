-- s3_65 Ambulatory invasive procedures < last month (item 65 Yes): 4155973 Outpatient procedure, 4004517 Ambulatory surgery + desc; 4322976 Procedure (exact; standard target of 405808008 Invasive procedure); procedure or history of event; no date restriction (G4, G11)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4155973, 4004517)
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 4322976
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 40770405)
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
