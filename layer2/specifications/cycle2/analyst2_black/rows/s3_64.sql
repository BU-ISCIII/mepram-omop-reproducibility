with oth as (
  select unnest(array[4169265, 4223622, 4205702, 4060422, 4306146, 4139147]) as concept_id
),
named as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4124377, 4070667, 4063122, 4122288, 4102679, 4014682)
  union
  select 4121349
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select unnest(array[3001062, 4160039, 3027027, 4234469, 46234711, 4206460, 46234706])
)
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from oth)
   or de.device_concept_id not in (select concept_id from named)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from oth)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from oth)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340204
  and o.value_as_concept_id = 37204304
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
