-- s3_70 Non-prosthetic surgery < last 12 months (item 63 Yes): 4301351 Surgical procedure + desc, minus desc of 37204304 Implantation procedure, 37204303 Insertion procedure, 4004517 Ambulatory surgery, 4164278 Catheterization and the valve, VP shunt, catheter, nasogastric tube and dialysis sets; procedure or history of event; no date restriction (G4, G11)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4301351)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37204304, 37204303, 4004517, 4164278,
                                   4145119, 4102679, 4014682, 42538119, 4165384,
                                   4107114, 4188466,
                                   4124377, 4179206, 4214115, 4052413, 4322380,
                                   4070667, 4035421, 4145656, 36715149, 4257824,
                                   4063122, 4227418,
                                   4120120, 46273700, 40480136, 4019967, 4324124, 4080169, 40482357)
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
