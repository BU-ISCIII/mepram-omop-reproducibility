with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 317002
),
vit as (
  select unnest(array[3004249, 4217013, 4326744, 3031203]) as concept_id
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3004249, 4217013)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3027598, 4239021)
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
    or (o.value_as_concept_id in (select concept_id from cs)
        and (o.observation_concept_id between 1340204 and 1340226
             or o.observation_concept_id in (4214956,4215685,3001062,40770405,4160001,4160039,46234706,
                                             46234708,46234710,46234711,37158808,3027027,4234469,3025141))))
union
select m.person_id
from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from vit)
  and (m.value_as_concept_id in (4267416, 45881666)
       or m.value_as_concept_id in (select concept_id from cs))
