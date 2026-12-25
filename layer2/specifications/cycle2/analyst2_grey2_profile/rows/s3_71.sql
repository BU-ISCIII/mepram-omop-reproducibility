with icu as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4138933
  union
  select 45877945
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340206
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
)
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from icu)
  and o.observation_concept_id in (select concept_id from hat)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from icu)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
