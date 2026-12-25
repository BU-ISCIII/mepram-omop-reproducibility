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
carr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4280828, 1243997, 36684426)
  union select unnest(array[4280828, 1243997, 36684426, 37079177, 37079267, 37079307, 37079385, 37079466])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (4015842, 4340379, 4340380, 197493, 44783356, 42535080, 1243842)
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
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
cr as (
  select 27 as dom, o.observation_id as id, o.person_id, o.observation_date as d
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carr)
     or o.value_as_concept_id in (select concept_id from carr)
  union all
  select 19, c.condition_occurrence_id, c.person_id, c.condition_start_date
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from carr)
),
orgr as (
  select 21 as dom, m.measurement_id as id, m.person_id, m.measurement_date as d
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id, o.person_id, o.observation_date
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
)
select cr.person_id
from cr
join idx i on i.person_id = cr.person_id
where cr.d between i.index_date - 365 and i.index_date
union
select g.person_id
from orgr g
join lnk l on l.d1 = g.dom and l.i1 = g.id
join cr on cr.dom = l.d2 and cr.id = l.i2
join idx i on i.person_id = g.person_id
where g.d between i.index_date - 365 and i.index_date
   or cr.d between i.index_date - 365 and i.index_date
union
select g.person_id
from orgr g
join lnk l on l.d1 = g.dom and l.i1 = g.id
join lnk l2 on l2.d1 = l.d2 and l2.i1 = l.i2
join cr on cr.dom = l2.d2 and cr.id = l2.i2
join idx i on i.person_id = g.person_id
where g.d between i.index_date - 365 and i.index_date
   or cr.d between i.index_date - 365 and i.index_date
