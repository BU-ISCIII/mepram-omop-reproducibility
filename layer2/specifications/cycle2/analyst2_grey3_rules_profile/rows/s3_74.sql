with hd as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4120120, 40480136, 46273700)
  union
  select unnest(array[4019967, 4146536, 4032243, 45876925, 36310349])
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
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from hd)
union
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from hd)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hd)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from hd)
  and (o.observation_concept_id in (select concept_id from att)
       or o.value_as_concept_id in (45876925, 36310349))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id
from @cdm.measurement m
where m.value_as_concept_id in (45876925, 36310349)
