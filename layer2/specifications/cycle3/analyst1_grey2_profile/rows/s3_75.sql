with neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296),
         (4253629), (4253746), (4157699), (45878588), (4139623), (42530718), (4142856), (4165520),
         (4272339), (45880729), (4129922), (45877986), (4160775), (4069590)
),
hx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select 1340204
  union select 4214956
  union select 4160039
),
pdo as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 40482357
),
pdp as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4324124
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from pdo)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
union
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from pdp)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hx)
  and (o.value_as_concept_id in (select concept_id from pdo)
       or o.value_as_concept_id in (select concept_id from pdp))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id = 45880237
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
