with src as (
  select unnest(array[4149860, 4279274, 35211337, 45602017, 45908185, 45914541]) as concept_id
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4120294, 37205044)
  union
  select concept_id from src
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select unnest(array[3001062, 4160039, 3027027, 4234469, 46234711, 4206460, 46234706,
                      46234710, 4303401, 37158808, 37158809, 46234707, 3025141])
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
   or co.condition_source_concept_id in (select concept_id from src)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or o.observation_source_concept_id in (select concept_id from src))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from cs)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
