with fs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4242843, 4157007, 4153516, 433740)
    and ca.descendant_concept_id not in (select x.descendant_concept_id from @cdm.concept_ancestor x
                                         where x.ancestor_concept_id in (439727))
  union select unnest(array[4242843, 4157007, 4153516, 433740])
),
att as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
  union select unnest(array[1340204, 4214956, 4215685, 4058419, 3002660, 3027027, 4234469, 46234711, 4160001, 46234706])
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
)
select c.person_id
from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from fs)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from fs)
       or (o.observation_concept_id in (select concept_id from att)
           and o.value_as_concept_id in (select concept_id from fs)))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
