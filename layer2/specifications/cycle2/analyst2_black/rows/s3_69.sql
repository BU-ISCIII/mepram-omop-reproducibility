with neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
fld as (
  select concept_id, split_part(concept_name, '.', 1) as tbl
  from @cdm.concept
  where vocabulary_id = 'CDM' and concept_class_id = 'Field'
),
lnk as (
  select 'M' as t1, m.measurement_id::bigint as id1,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O' else 'C' end as t2,
         m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence')
  union
  select 'O', o.observation_id::bigint,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O' else 'C' end,
         o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence')
  union
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' else 'C' end,
         fr.fact_id_1::bigint,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' else 'C' end,
         fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (19, 21, 27) and fr.domain_concept_id_2 in (19, 21, 27)
),
rl as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
crec as (
  select 'O' as t, o.observation_id::bigint as rid, o.person_id,
         case when coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
                   and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
                   and coalesce(o.value_as_number, 1) <> 0
                   and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
              then 1 else 0 end as pos
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
     or (o.value_as_concept_id in (select concept_id from car)
         and o.observation_concept_id in (select concept_id from hat))
  union all
  select 'C', c.condition_occurrence_id::bigint, c.person_id, 1
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from car)
),
orec as (
  select 'M' as t, m.measurement_id::bigint as rid
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'O', o.observation_id::bigint
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
     or o.observation_concept_id in (select concept_id from org)
)
select c.person_id
from crec c
where c.pos = 1
union
select c.person_id
from crec c
join rl on rl.t1 = c.t and rl.id1 = c.rid
join orec r on r.t = rl.t2 and r.rid = rl.id2
