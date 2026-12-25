with neg(concept_id) as (values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4253629), (4124462), (45878582), (45878588), (4272339), (45880729), (763692), (45876662), (4118638), (45884119), (4301433), (45878559), (4129922), (45877986), (4139623), (4069590), (45884153)),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 435371
  union
  select c.concept_id
  from @cdm.concept c
  where c.concept_id = 3661548
),
temp_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3020891, 4302666, 3006322, 4218834, 4174894, 45771331)
),
val(concept_id) as (values (435371), (3661548), (4267416), (45881666), (4083207), (4155143), (4053347), (1990315))
select c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from temp_cs)
  and m.value_as_concept_id in (select concept_id from val)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from temp_cs)
  and o.value_as_concept_id in (select concept_id from val)
