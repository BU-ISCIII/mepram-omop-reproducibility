-- s3_36 Neoplasia, solid (item 20 = 2 or 3): history rows 1340204 History of event with value exactly 443392 Malignant neoplastic disease (item 20 = 2) or 432851 Metastatic malignant neoplasm (item 20 = 3); item 21 cancer types not used (G4 revised; E1, E3, E4, E5, E11)
with cs(concept_id) as (
  values (443392), (432851)
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340204
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
