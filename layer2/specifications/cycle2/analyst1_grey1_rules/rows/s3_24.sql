with fs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4120294, 37205044)
  union select unnest(array[4120294, 37205044])
),
src as (
  select unnest(array[4149860, 4279274, 4012229, 3532823, 40304492, 40304488, 4118585, 40319943,
                      44813617, 4012228, 40304491, 4010540, 40319988, 44813648]) as concept_id
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
)
select c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from fs)
   or c.condition_source_concept_id in (select concept_id from src)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from fs)
       or o.observation_source_concept_id in (select concept_id from src)
       or (o.observation_concept_id in (46234710, 46234706, 4160001, 37158808)
           and (o.value_as_concept_id in (select concept_id from fs)
                or o.value_as_concept_id in (select concept_id from src))))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
