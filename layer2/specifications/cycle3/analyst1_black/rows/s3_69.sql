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
fld(field_concept_id, dom) as (
  values (1147049, 36), (1147822, 36), (1147138, 21), (1147729, 21),
         (1147165, 27), (1147762, 27), (1147127, 19), (1147663, 19)
),
lk0 as (
  select 21 as d1, m.measurement_id as id1, f.dom as d2, m.measurement_event_id as id2
  from @cdm.measurement m
  join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o
  join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select fr.domain_concept_id_1, fr.fact_id_1, fr.domain_concept_id_2, fr.fact_id_2
  from @cdm.fact_relationship fr
),
lk as (
  select lk0.d1, lk0.id1, lk0.d2, lk0.id2 from lk0
  union
  select lk0.d2, lk0.id2, lk0.d1, lk0.id1 from lk0
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
),
car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
),
cc as (
  select 27 as d, o.observation_id as id, o.person_id,
         o.observation_concept_id as cid, o.value_as_concept_id as vc,
         o.qualifier_concept_id as qc, o.value_as_number as vn, o.value_as_string as vs
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
  union all
  select 27, o.observation_id, o.person_id,
         o.value_as_concept_id, cast(null as integer),
         o.qualifier_concept_id, o.value_as_number, cast(null as varchar)
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from hx)
    and o.value_as_concept_id in (select concept_id from car)
  union all
  select 19, co.condition_occurrence_id, co.person_id,
         co.condition_concept_id, cast(null as integer),
         cast(null as integer), cast(null as numeric), cast(null as varchar)
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car)
),
orgn as (
  select 21 as d, m.measurement_id as id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
     or o.observation_concept_id in (select concept_id from org)
),
ccn as (
  select cc.*
  from cc
  where coalesce(cc.vc, 0) not in (select concept_id from neg)
    and coalesce(cc.qc, 0) not in (select concept_id from neg)
    and coalesce(cc.vn, 1) <> 0
    and lower(coalesce(cc.vs, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
)
select cc.person_id
from cc
where cc.vc in (select concept_id from org)
  and coalesce(cc.qc, 0) not in (select concept_id from neg)
union
select ccn.person_id
from ccn
where ccn.cid not in (4280828, 1243997, 1076330)
union
select ccn.person_id
from ccn
where exists (
        select 1
        from lk l1
        join orgn on orgn.d = l1.d2 and orgn.id = l1.id2
        where l1.d1 = ccn.d and l1.id1 = ccn.id)
   or exists (
        select 1
        from lk l1
        join lk l2 on l2.d1 = l1.d2 and l2.id1 = l1.id2
        join orgn on orgn.d = l2.d2 and orgn.id = l2.id2
        where l1.d1 = ccn.d and l1.id1 = ccn.id
          and l1.d2 in (21, 27, 36))
