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
nm as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4124377, 4179206, 4008499, 4070667, 4035421, 4145656,
                                   4063122, 4107114, 40492327, 4102679, 42538119)
  union select 4095054
)
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id not in (select concept_id from nm)
union
select o.person_id
from @cdm.observation o
join @cdm.concept c on c.concept_id = o.value_as_concept_id
where o.observation_concept_id in (select concept_id from hx)
  and c.domain_id = 'Device'
  and o.value_as_concept_id not in (select concept_id from nm)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
