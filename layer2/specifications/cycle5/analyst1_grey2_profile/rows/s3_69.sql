/* s3_69 Colonisation with organism (items 81-85): carrier record, desc(4280828 Carrier of infectious organism) minus virus carriers (HIV, viral hepatitis, HTLV-1), whose organism is filled: organism as value (any carrier value), an organism-specific carrier concept (non-negated, or as history-of value), or an organism row linked within 2 hops (E3, E8). No date restriction (E11) */
with
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632 and ca.descendant_concept_id not in (37017134, 4249826)
),
carrier as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (44783356, 4015842, 42535080)
),
orgcar as (
  select concept_id from carrier where concept_id not in (4280828, 1243997, 1243842)
),
fr as (
  select case f.domain_concept_id_1 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t1,
         f.fact_id_1::bigint as id1,
         case f.domain_concept_id_2 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t2,
         f.fact_id_2::bigint as id2
  from @cdm.fact_relationship f
),
evl as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         split_part(c.concept_name, '.', 1) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join @cdm.concept c on c.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation', o.observation_id::bigint, split_part(c.concept_name, '.', 1), o.observation_event_id::bigint
  from @cdm.observation o join @cdm.concept c on c.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select split_part(c.concept_name, '.', 1), ee.event_id::bigint, 'episode', ee.episode_id::bigint
  from @cdm.episode_event ee join @cdm.concept c on c.concept_id = ee.episode_event_field_concept_id
),
lk as (
  select t1, id1, t2, id2 from fr
  union select t2, id2, t1, id1 from fr
  union select t1, id1, t2, id2 from evl
  union select t2, id2, t1, id1 from evl
),
car as (
  select o.observation_id::bigint as id, o.person_id, o.observation_concept_id as c, o.value_as_concept_id as val,
         o.qualifier_concept_id as q, o.value_as_number as num, o.value_as_string as vs
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carrier)
),
orgnode as (
  select 'measurement'::text as t, m.measurement_id::bigint as id
  from @cdm.measurement m where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation', o.observation_id::bigint
  from @cdm.observation o where o.observation_concept_id in (select concept_id from org)
),
h1 as (
  select c.person_id, c.id as cid, l.t2 as t, l.id2 as id
  from car c join lk l on l.t1 = 'observation' and l.id1 = c.id
  where l.t2 not in ('other', 'person') and l.t2 not like 'visit%'
),
h2 as (
  select h.person_id, h.cid, l.t2 as t, l.id2 as id
  from h1 h join lk l on l.t1 = h.t and l.id1 = h.id
  where l.t2 not in ('other', 'person') and l.t2 not like 'visit%'
)
select c.person_id
from car c
where c.val in (select concept_id from org)
   or (c.c in (select concept_id from orgcar)
       and coalesce(c.val, 0) not in (select concept_id from neg)
       and coalesce(c.q, 0) not in (select concept_id from neg)
       and coalesce(c.num, 1) <> 0
       and coalesce(lower(trim(c.vs)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (1340204, 4214956)
  and o.value_as_concept_id in (select concept_id from orgcar)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select h.person_id
from (select person_id, t, id from h1 union select person_id, t, id from h2) h
join orgnode n on n.t = h.t and n.id = h.id
