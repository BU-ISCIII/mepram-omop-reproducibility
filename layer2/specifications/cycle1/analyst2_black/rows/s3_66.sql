with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
),
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 196152, 195856, 435613, 441589, 435785,
                                4226263, 4283893, 372328)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (196236, 132797, 132736, 439727, 4291005, 4012113, 194984, 4280828)
  union
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 201901
),
mdrinf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 37016308
),
mdrset as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 37016308)
  union
  select unnest(array[36307673, 1621092, 36304673])
),
fld as (
  select c.concept_id,
         case split_part(lower(c.concept_name), '.', 1)
           when 'measurement' then 21 when 'observation' then 27 when 'specimen' then 36
           when 'condition_occurrence' then 19 when 'procedure_occurrence' then 10
           when 'device_exposure' then 17 when 'drug_exposure' then 13 end as dom
  from @cdm.concept c
  where c.vocabulary_id = 'CDM' and c.concept_class_id = 'Field'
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
anchor as (
  select co.person_id, 19 as dom, co.condition_occurrence_id as id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and co.condition_start_date < i.index_date
  union
  select o.person_id, 27, o.observation_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where o.observation_date < i.index_date
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from inf)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0)
      or (o.value_as_concept_id in (select concept_id from inf)
          and (o.observation_concept_id between 1340204 and 1340226
               or o.observation_concept_id in (4214956, 4215685, 3001062))))
),
mfact as (
  select 21 as dom, m.measurement_id as id from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdrset)
         or m.value_as_concept_id in (select concept_id from mdrset))
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
  union all
  select 27, o.observation_id from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdrset)
         or o.value_as_concept_id in (select concept_id from mdrset)
         or o.qualifier_concept_id in (select concept_id from mdrset))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown')
  union all
  select 19, co.condition_occurrence_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from mdrset)
),
r1 as (
  select distinct a.person_id, l.d2 as dom, l.i2 as id
  from anchor a join lnk l on l.d1 = a.dom and l.i1 = a.id
),
r2 as (
  select distinct r.person_id, l.d2 as dom, l.i2 as id
  from r1 r join lnk l on l.d1 = r.dom and l.i1 = r.id
),
r3 as (
  select distinct r.person_id, l.d2 as dom, l.i2 as id
  from r2 r join lnk l on l.d1 = r.dom and l.i1 = r.id
),
reach as (
  select person_id, dom, id from anchor
  union select person_id, dom, id from r1
  union select person_id, dom, id from r2
  union select person_id, dom, id from r3
)
select r.person_id
from reach r
join mfact f on f.dom = r.dom and f.id = r.id
union
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from mdrinf)
  and co.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_date < i.index_date
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from mdrinf)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0)
    or (o.value_as_concept_id in (select concept_id from mdrinf)
        and (o.observation_concept_id between 1340204 and 1340226
             or o.observation_concept_id in (4214956, 4215685, 3001062))))
