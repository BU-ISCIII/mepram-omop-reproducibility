-- s3_24 Symptom Tenesmus (item 33 = 7): 4120294 Anorectal tenesmus, 37205044 Tenesmus of urinary bladder + desc; unmapped source 4149860 Tenesmus (G12)
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4120294, 37205044)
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
union
select co.person_id
from @cdm.condition_occurrence co
where coalesce(co.condition_concept_id, 0) = 0
  and co.condition_source_concept_id = 4149860
union
select o.person_id
from @cdm.observation o
where coalesce(o.observation_concept_id, 0) = 0
  and o.observation_source_concept_id = 4149860
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
