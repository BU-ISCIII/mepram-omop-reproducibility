-- s3_32 Sign Hypothermia < 36 C (item 36 = 1): 3661548 Body temperature below reference range + desc (includes 435371 Hypothermia); or body temperature record with a low value
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3661548, 435371)
),
temp_attr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3020891, 4302666)
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 45771331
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
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from temp_attr)
  and (m.value_as_concept_id in (select concept_id from cs)
       or m.value_as_concept_id in (4267416, 45881666, 4083207, 4155143))
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from temp_attr)
  and (o.value_as_concept_id in (select concept_id from cs)
       or o.value_as_concept_id in (4267416, 45881666, 4083207, 4155143))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
