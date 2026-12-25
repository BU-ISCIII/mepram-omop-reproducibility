with er as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
     or v.visit_concept_id in (9203, 262)
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from er e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                   where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
mdi as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37016308, 440940, 4228938, 4229404, 4260333, 37394468, 37016724,
                                   37171368, 45768770, 40492698, 37017354)
),
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373)
  union select unnest(array[432250, 4328373])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (132797, 196236, 439727, 4291005, 4280828)
),
mset as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
  union select unnest(array[37017134, 45770553, 37018321, 36307673, 1621092, 1988251, 21491103])
),
hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
  union select unnest(array[1340204, 4214956, 4215685, 4058419, 3002660])
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
fld as (
  select c.concept_id,
         case c.concept_name
           when 'measurement.measurement_id' then 21
           when 'observation.observation_id' then 27
           when 'condition_occurrence.condition_occurrence_id' then 19
           when 'specimen.specimen_id' then 36
         end as dom
  from @cdm.concept c
  where c.vocabulary_id = 'CDM'
    and c.concept_name in ('measurement.measurement_id', 'observation.observation_id',
                           'condition_occurrence.condition_occurrence_id', 'specimen.specimen_id')
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1 as i1, fr.domain_concept_id_2 as d2, fr.fact_id_2 as i2
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2, fr.domain_concept_id_1, fr.fact_id_1
  from @cdm.fact_relationship fr
  union
  select 21, m.measurement_id, f.dom, m.measurement_event_id
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select f.dom, m.measurement_event_id, 21, m.measurement_id
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select f.dom, o.observation_event_id, 27, o.observation_id
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
),
anc as (
  select 19 as dom, c.condition_occurrence_id as id
  from @cdm.condition_occurrence c
  join idx i on i.person_id = c.person_id
  where c.condition_concept_id in (select concept_id from inf)
    and c.condition_start_date < i.index_date
  union
  select 27, o.observation_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where (o.observation_concept_id in (select concept_id from inf)
         or (o.observation_concept_id in (select concept_id from hist)
             and o.value_as_concept_id in (select concept_id from inf)))
    and o.observation_date < i.index_date
),
mrec as (
  select 21 as dom, m.measurement_id as id, m.person_id
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mset)
         or m.value_as_concept_id in (select concept_id from mset))
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
  union
  select 27, o.observation_id, o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mset)
         or o.value_as_concept_id in (select concept_id from mset))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
)
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from mdi)
  and c.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from mdi)
       or (o.observation_concept_id in (select concept_id from hist)
           and o.value_as_concept_id in (select concept_id from mdi)))
  and o.observation_date < i.index_date
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select r.person_id
from mrec r
join lnk l on l.d1 = r.dom and l.i1 = r.id
join anc a on a.dom = l.d2 and a.id = l.i2
union
select r.person_id
from mrec r
join lnk l on l.d1 = r.dom and l.i1 = r.id
join lnk l2 on l2.d1 = l.d2 and l2.i1 = l.i2
join anc a on a.dom = l2.d2 and a.id = l2.i2
