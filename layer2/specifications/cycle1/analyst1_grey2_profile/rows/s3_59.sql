-- s3_59 Hospital admission < last 12 months (item 60 Yes): OBSERVATION 1340218 History of event within 1 year with value 8715 Hospital admission + desc, qualifier not negated; no date restriction (G4, G11 revised; E3, E4, E5)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 8715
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
