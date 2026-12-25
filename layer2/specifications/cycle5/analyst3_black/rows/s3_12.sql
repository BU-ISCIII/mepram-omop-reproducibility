with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 200219
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4167250, 4152353, 4090433, 4010657)
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296,
                         45878588, 4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623,
                         42530718, 4032324, 4030249, 40481925, 4129922, 45877986, 4301433, 45878559)
),
att as (
  select c.concept_id from @cdm.concept c where c.concept_id in (46234710, 46234706)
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
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from cs)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
