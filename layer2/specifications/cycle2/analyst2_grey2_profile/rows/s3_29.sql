with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 37162916
  union
  select 4178904
),
tmp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3020891, 4302666)
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
att as (
  select unnest(array[4160039, 3027027, 4234469, 46234711, 4206460, 46234706,
                      46234710, 4303401, 37158808, 37158809, 46234707, 3025141]) as concept_id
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
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from cs)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cs)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(m.value_as_number, 1) <> 0
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from tmp)
  and (m.value_as_concept_id in (4328749, 4084765, 4155142)
       or m.value_as_concept_id in (select concept_id from cs))
