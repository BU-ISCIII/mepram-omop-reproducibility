-- s3_70 Non-prosthetic surgery < last 12 months (item 63 Yes): OBSERVATION 1340218 History of event within 1 year with value 4301351 Surgical procedure + desc, minus desc of 37204304 Implantation procedure, 37204303 Insertion procedure and 4004517 Ambulatory surgery; qualifier not negated (G4, G11 revised; E3, E4, E5, E11)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4301351
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37204304, 37204303, 4004517)
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
