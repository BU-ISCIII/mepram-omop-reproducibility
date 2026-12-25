with adm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 8715
  union
  select unnest(array[4205408, 4214577, 45884746])
),
w1m as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
)
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from adm)
  and o.observation_concept_id in (1340204, 1340219, 1340225, 1340224, 1340218)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from adm)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from w1m)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from w1m)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
