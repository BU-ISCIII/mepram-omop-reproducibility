with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
epi as (select v.visit_occurrence_id from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id where v.visit_start_date >= i.index_date),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
hany as (
  select generate_series(1340204, 1340226) as concept_id
  union
  select unnest(array[4214956,4215685,40770405,3001062,3002660,4160039])
),
fld as (
  select c.concept_id,
         case lower(c.concept_name)
           when 'measurement.measurement_id' then 'm'
           when 'observation.observation_id' then 'o'
           when 'specimen.specimen_id' then 's'
           when 'condition_occurrence.condition_occurrence_id' then 'c'
           when 'drug_exposure.drug_exposure_id' then 'd'
           when 'procedure_occurrence.procedure_occurrence_id' then 'p'
           when 'device_exposure.device_exposure_id' then 'x'
         end as t
  from @cdm.concept c
  where c.vocabulary_id = 'CDM'
    and lower(c.concept_name) in ('measurement.measurement_id','observation.observation_id','specimen.specimen_id','condition_occurrence.condition_occurrence_id','drug_exposure.drug_exposure_id','procedure_occurrence.procedure_occurrence_id','device_exposure.device_exposure_id')
),
dom as (select * from (values (21,'m'),(27,'o'),(36,'s'),(19,'c'),(13,'d'),(10,'p'),(17,'x')) v(domain_concept_id, t)),
lnk as (
  select 'm'::text as t1, m.measurement_id::bigint as id1, f.t as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'o'::text, o.observation_id::bigint, f.t, o.observation_event_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.t, fr.fact_id_1::bigint, d2.t, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.domain_concept_id = fr.domain_concept_id_1
  join dom d2 on d2.domain_concept_id = fr.domain_concept_id_2
),
lk as (select t1, id1, t2, id2 from lnk union select t2, id2, t1, id1 from lnk),
inf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 195856, 435613, 4328373, 132736)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 4012113, 132797, 196236, 4280828, 4106092)
),
mdrinf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37016308, 4249827, 37394537, 44806682)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4326837)
),
mdrv as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37017134, 45770553, 37018321, 37018324)
  union
  select unnest(array[36307673, 1621092, 21491103])
  union
  select concept_id from mdrinf
),
pinf as (
  select 'c'::text as t, c.condition_occurrence_id::bigint as id, c.person_id, c.condition_concept_id as cid
  from @cdm.condition_occurrence c join idx i on i.person_id = c.person_id
  where c.condition_concept_id in (select concept_id from inf)
    and c.condition_start_date < i.index_date
    and (c.visit_occurrence_id is null or c.visit_occurrence_id not in (select visit_occurrence_id from epi))
  union all
  select 'o'::text, o.observation_id::bigint, o.person_id, o.observation_concept_id
  from @cdm.observation o join idx i on i.person_id = o.person_id
  where o.observation_concept_id in (select concept_id from inf)
    and o.observation_date < i.index_date
    and (o.visit_occurrence_id is null or o.visit_occurrence_id not in (select visit_occurrence_id from epi))
    and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
    and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
    and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
),
ev as (
  select 'm'::text as t, m.measurement_id::bigint as id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from mdrv)
     or (m.measurement_concept_id in (select concept_id from mdrv)
         and (m.value_as_concept_id is null or m.value_as_concept_id not in (select concept_id from neg))
         and not (m.value_as_concept_id is null and coalesce(m.value_as_number, -1) = 0))
  union all
  select 'o'::text, o.observation_id::bigint
  from @cdm.observation o
  where ((o.value_as_concept_id in (select concept_id from mdrv) or o.qualifier_concept_id in (select concept_id from mdrv))
         and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg)))
     or (o.observation_concept_id in (select concept_id from mdrv)
         and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
         and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
         and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
         and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal'))
  union all
  select 'c'::text, c.condition_occurrence_id::bigint
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from mdrv)
)
select p.person_id from pinf p
where p.cid in (select concept_id from mdrinf)
union
select p.person_id from pinf p
join lk a on a.t1 = p.t and a.id1 = p.id
join ev e on e.t = a.t2 and e.id = a.id2
union
select p.person_id from pinf p
join lk a on a.t1 = p.t and a.id1 = p.id
join lk b on b.t1 = a.t2 and b.id1 = a.id2
join ev e on e.t = b.t2 and e.id = b.id2
union
select o.person_id from @cdm.observation o join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from hany)
  and o.value_as_concept_id in (select concept_id from mdrinf)
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
  and o.observation_date < i.index_date
