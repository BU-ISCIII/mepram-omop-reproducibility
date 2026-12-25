with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4141062, 4260205, 37162916)
  union
  select concept_id from @cdm.concept where concept_id = 4178904
),
va(concept_id) as (values (45879562),(45878866)),
vit(concept_id) as (values (3020891),(3006322),(3022060),(3025085),(3025163),(3025926),(4302666)),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),
  (4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),
  (4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1340204, 40481925, 4030249, 4032324)
),
flag as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from cs)
  union
  select o.person_id from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from cs)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and o.value_as_number is distinct from 0)
      or ((o.value_as_concept_id in (select concept_id from cs) or o.value_as_concept_id in (select concept_id from va))
          and o.observation_concept_id not in (select concept_id from hx)))
  union
  select m.person_id from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from cs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and m.value_as_number is distinct from 0)
     or m.value_as_concept_id in (select concept_id from cs)
     or m.value_as_concept_id in (select concept_id from va)
     or (m.measurement_concept_id in (select concept_id from vit) and m.value_as_concept_id in (4328749, 45876384))
)
select person_id from flag
union
select m.person_id from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from vit)
  and m.value_as_number > 38
  and not exists (select 1 from flag)
