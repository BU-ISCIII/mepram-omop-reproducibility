with carr as (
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
cr as (
  select 27 as dom, o.observation_id as id, o.person_id,
         case when coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
               and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
               and coalesce(o.value_as_number, 1) <> 0
               and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
              then 1 else 0 end as pos
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carr)
     or o.value_as_concept_id in (select concept_id from carr)
  union all
  select 19, c.condition_occurrence_id, c.person_id, 1
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from carr)
),
orgr as (
  select 21 as dom, m.measurement_id as id, m.person_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id, o.person_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
)
select cr.person_id from cr where cr.pos = 1
union
select g.person_id
from orgr g
join lnk l on l.d1 = g.dom and l.i1 = g.id
join cr on cr.dom = l.d2 and cr.id = l.i2
union
select g.person_id
from orgr g
join lnk l on l.d1 = g.dom and l.i1 = g.id
join lnk l2 on l2.d1 = l.d2 and l2.i1 = l.i2
join cr on cr.dom = l2.d2 and cr.id = l2.i2
