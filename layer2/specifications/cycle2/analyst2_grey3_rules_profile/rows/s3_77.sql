with ds as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4122288
),
ps as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4188466
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
att as (
  select concept_id from hat
  union
  select unnest(array[3001062, 4160039, 3027027, 4234469, 46234711, 4206460, 46234706])
)
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from ds)
union
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from ps)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from ds)
       or o.observation_concept_id in (select concept_id from ps))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select o.person_id
from @cdm.observation o
where (o.value_as_concept_id in (select concept_id from ds)
       or o.value_as_concept_id in (select concept_id from ps))
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id = 40492327
  and o.observation_concept_id in (select concept_id from hat)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
