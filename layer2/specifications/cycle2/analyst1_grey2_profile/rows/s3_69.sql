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
  union select 4259632
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (37017134, 45770553, 37018321)
  except
  select unnest(array[37017134, 45770553, 37018321, 36307673, 1621092, 1988251, 21491103])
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
         end as dom
  from @cdm.concept c
  where c.vocabulary_id = 'CDM'
    and c.concept_name in ('measurement.measurement_id', 'observation.observation_id',
                           'condition_occurrence.condition_occurrence_id')
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1 as i1, fr.domain_concept_id_2 as d2, fr.fact_id_2 as i2
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2, fr.domain_concept_id_1, fr.fact_id_1
  from @cdm.fact_relationship fr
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
  select 27 as dom, o.observation_id as id, o.person_id, o.value_as_concept_id as val
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from carr)
         or o.value_as_concept_id in (select concept_id from carr))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
  union all
  select 19, c.condition_occurrence_id, c.person_id, null::integer
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from carr)
),
orgr as (
  select 27 as dom, o.observation_id as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
     or o.value_as_concept_id in (select concept_id from org)
  union all
  select 21, m.measurement_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
)
select cr.person_id
from cr
where cr.val in (select concept_id from org)
union
select cr.person_id
from cr
join lnk l on l.d1 = cr.dom and l.i1 = cr.id
join orgr g on g.dom = l.d2 and g.id = l.i2
