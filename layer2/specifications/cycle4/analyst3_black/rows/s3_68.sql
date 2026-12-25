with neg(concept_id) as (values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4253629), (4124462), (45878582), (45878588), (4272339), (45880729), (763692), (45876662), (4118638), (45884119), (4301433), (45878559), (4129922), (45877986), (4139623), (4069590), (45884153)),
hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1242869
  union
  select c.concept_id
  from @cdm.concept c
  where c.concept_id in (37204304, 40481840, 4033677)
),
oth(concept_id) as (values (4265443), (45766277), (35225431), (45581095), (45756555), (35225425), (45542502), (1576301))
select x.person_id
from @cdm.procedure_occurrence x
where x.procedure_concept_id in (select concept_id from cs)
  and coalesce(x.procedure_source_concept_id, 0) not in (select concept_id from oth)
union
select x.person_id
from @cdm.device_exposure x
where x.device_concept_id in (select concept_id from cs)
  and coalesce(x.device_source_concept_id, 0) not in (select concept_id from oth)
union
select o.person_id
from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or (o.observation_concept_id in (select concept_id from hist)
           and o.value_as_concept_id in (select concept_id from cs)))
  and coalesce(o.observation_source_concept_id, 0) not in (select concept_id from oth)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
