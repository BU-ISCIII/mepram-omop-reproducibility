with er as (
  select distinct descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id in (9203, 262)
),
vis as (
  select vo.person_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when er.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join er on er.concept_id = vo.visit_concept_id
),
ed as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join vis v on v.person_id = p.person_id and v.rn = 1
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
edv as (
  select vo.visit_occurrence_id
  from @cdm.visit_occurrence vo
  join ed on ed.person_id = vo.person_id
  where vo.visit_start_date >= ed.index_date
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 196236
),
sepsis as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sep)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
  union
  select o.person_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from sep)
    and o.observation_concept_id in (3027027, 4234469, 46234711, 4206460, 46234706, 4160039)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
pos as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('positive', 'detected', 'present', 'yes', 'growth', 'bacteria identified',
                                'organism identified', 'isolated')
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select unnest(array[37017134, 45770553, 37118023])
),
hc as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1340204, 4280828)
),
bsp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4001225
  except
  select unnest(array[762635, 4002219, 764128])
),
btest as (
  select concept_id_1 as concept_id from @cdm.concept_relationship
  where relationship_id = 'Has system' and invalid_reason is null
    and concept_id_2 in (1029919, 1012572, 1029928, 1029929, 1029931, 1029932, 1029933)
  union
  select concept_id_1 from @cdm.concept_relationship
  where relationship_id = 'Has specimen' and invalid_reason is null
    and concept_id_2 in (select concept_id from bsp)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4107893, 46273413)
),
mtest as (
  select concept_id_1 as concept_id from @cdm.concept_relationship
  where relationship_id = 'Has method' and invalid_reason is null
    and concept_id_2 in (1028950, 1028852, 1028871, 1028872, 1029180, 1029343, 1018625, 1018626, 1029097)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4189544, 46273413)
  union
  select 3002619
),
fld as (
  select concept_id, split_part(concept_name, '.', 1) as tbl
  from @cdm.concept
  where vocabulary_id = 'CDM' and concept_class_id = 'Field'
),
lnk as (
  select 'M' as t1, m.measurement_id::bigint as id1,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O'
                    when 'condition_occurrence' then 'C' else 'S' end as t2,
         m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence', 'specimen')
  union
  select 'O', o.observation_id::bigint,
         case f.tbl when 'measurement' then 'M' when 'observation' then 'O'
                    when 'condition_occurrence' then 'C' else 'S' end,
         o.observation_event_id::bigint
  from @cdm.observation o
  join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
    and f.tbl in ('measurement', 'observation', 'condition_occurrence', 'specimen')
  union
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' when 19 then 'C' else 'S' end,
         fr.fact_id_1::bigint,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' when 19 then 'C' else 'S' end,
         fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (19, 21, 27, 36) and fr.domain_concept_id_2 in (19, 21, 27, 36)
),
lk as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
bspl as (
  select lk.t1 as t, lk.id1 as rid
  from lk
  join @cdm.specimen s on s.specimen_id = lk.id2
  where lk.t2 = 'S' and lk.t1 in ('M', 'O')
    and s.specimen_concept_id in (select concept_id from bsp)
),
bc as (
  select m.person_id
  from @cdm.measurement m
  join ed on ed.person_id = m.person_id
  where (m.value_as_concept_id in (select concept_id from org)
         or (m.measurement_concept_id in (select concept_id from mtest)
             and (m.value_as_concept_id in (select concept_id from pos)
                  or (m.measurement_concept_id = 46273413
                      and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)))))
    and (m.measurement_concept_id in (select concept_id from btest)
         or m.measurement_id in (select rid from bspl where t = 'M'))
    and (m.visit_occurrence_id in (select visit_occurrence_id from edv)
         or (m.visit_occurrence_id is null and m.measurement_date >= ed.index_date))
  union
  select o.person_id
  from @cdm.observation o
  join ed on ed.person_id = o.person_id
  where ((o.observation_concept_id in (select concept_id from org)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
         or (o.value_as_concept_id in (select concept_id from org)
             and o.observation_concept_id not in (select concept_id from hc)))
    and o.observation_id in (select rid from bspl where t = 'O')
    and (o.visit_occurrence_id in (select visit_occurrence_id from edv)
         or (o.visit_occurrence_id is null and o.observation_date >= ed.index_date))
)
select p.person_id,
       ed.index_date,
       case when p.person_id in (select person_id from sepsis) then 1 else 0 end as sepsis,
       case when p.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from @cdm.person p
join ed on ed.person_id = p.person_id
