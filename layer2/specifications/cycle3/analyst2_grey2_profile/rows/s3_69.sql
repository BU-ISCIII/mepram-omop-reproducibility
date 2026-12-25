with car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828
  union
  select 4280828
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
c as (
  select o.observation_id::bigint as oid, o.person_id, o.value_as_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
),
lk0 as (
  select fr.fact_id_1::bigint as a, fr.fact_id_2::bigint as b
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
  union
  select o.observation_id::bigint, o.observation_event_id::bigint
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147165
    and o.observation_event_id is not null
),
lk as (
  select a, b from lk0
  union
  select b, a from lk0
)
select c.person_id
from c
where c.value_as_concept_id in (select concept_id from org)
union
select c.person_id
from c
join lk on lk.a = c.oid
join @cdm.observation o2 on o2.observation_id = lk.b and o2.person_id = c.person_id
where o2.observation_concept_id in (select concept_id from org)
  and not (o2.observation_concept_id = 37017134 and o2.value_as_concept_id is not null)
