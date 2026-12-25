-- s3_12 Symptom Abdominal pain (item 33 = 11): 200219 + desc, minus renal-fossa pain set 4167250, 4012551, 4152353, 4090433 (G3)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (200219)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4167250, 4012551, 4152353, 4090433)
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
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
where o.observation_concept_id in (46234710, 46234707, 37158809, 37158808, 3019237)
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
