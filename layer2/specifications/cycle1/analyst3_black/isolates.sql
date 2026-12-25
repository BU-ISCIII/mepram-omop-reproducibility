with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
epi as (select v.visit_occurrence_id from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id where v.visit_start_date >= i.index_date),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
pos as (select unnest(array[9191,45884084,4126681,45877985,4188539,45877994,4181412,45879438,4135944,45879152,4011063]) as concept_id),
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
bcn as (
  select unnest(array[3023368,3005745,3006673,3027095,3027759,3017348,3024543,3017879,3004730,3007827,3049876,3053320,3045060,3045264,3009171,1470017,1469621,1175303,1175306,1175374,1175589]) as concept_id
  union
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4107893
),
gcu as (
  select unnest(array[3002619,3013867,3011298,3024461,3042936,3036944,3007312,3045560,3045058,3046647,3043578,3044420,3046136,3043867,3053009,3049818,3048895,3044387,3046547,3043307,3046504,3043007,3043573,3000494,3000372,4016945,4189544]) as concept_id
),
blood as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225),
org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632),
ent as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716),
mdr as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321, 37018324, 37016308)
  union
  select unnest(array[36307673, 1621092, 21491103])
),
cul as (
  select 'm'::text as t, m.measurement_id::bigint as id, m.person_id, m.measurement_concept_id as cid,
         m.value_as_concept_id as val, null::integer as qual, m.value_as_number as num, m.value_source_value as vs,
         m.measurement_date as dt, m.visit_occurrence_id as vid
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bcn)
     or m.measurement_concept_id in (select concept_id from gcu)
  union all
  select 'o'::text, o.observation_id::bigint, o.person_id, o.observation_concept_id,
         o.value_as_concept_id, o.qualifier_concept_id, o.value_as_number, o.value_as_string,
         o.observation_date, o.visit_occurrence_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from bcn)
     or o.observation_concept_id in (select concept_id from gcu)
),
spec as (
  select 's'::text as t, s.specimen_id::bigint as id
  from @cdm.specimen s
  where s.specimen_concept_id in (select concept_id from blood)
),
bc as (
  select c.t, c.id, c.person_id, c.cid, c.val, c.qual, c.num, c.vs
  from cul c
  join idx i on i.person_id = c.person_id
  where (c.vid in (select visit_occurrence_id from epi) or (c.vid is null and c.dt >= i.index_date))
    and (c.cid in (select concept_id from bcn)
         or exists (select 1 from lk join spec s on s.t = lk.t2 and s.id = lk.id2
                    where lk.t1 = c.t and lk.id1 = c.id))
),
iso_org as (
  select b.t, b.id, b.person_id, b.cid, b.qual, b.val as organism_concept_id
  from bc b
  where b.val in (select concept_id from org)
),
iso as (
  select t, id, person_id, cid, qual, organism_concept_id from iso_org
  union all
  select b.t, b.id, b.person_id, b.cid, b.qual, null::integer
  from bc b
  where b.val in (select concept_id from pos)
    and not exists (select 1 from iso_org x where x.person_id = b.person_id)
),
sn as (
  select lk.id2 as sid, count(distinct i.t || ':' || i.id::text) as n
  from iso i
  join lk on lk.t1 = i.t and lk.id1 = i.id
  where lk.t2 = 's'
  group by lk.id2
),
anc as (
  select i.t as it, i.id as iid, i.t as atb, i.id as aid from iso i
  union
  select i.t, i.id, 's'::text, lk.id2
  from iso i
  join lk on lk.t1 = i.t and lk.id1 = i.id and lk.t2 = 's'
  join sn on sn.sid = lk.id2 and sn.n = 1
),
la as (
  select a.it, a.iid, 'm'::text as t, m.measurement_id::bigint as id, m.measurement_concept_id as cid,
         m.value_as_concept_id as val, null::integer as qual, m.value_as_number as num, m.value_source_value as vs
  from anc a
  join lk on lk.t1 = a.atb and lk.id1 = a.aid and lk.t2 = 'm'
  join @cdm.measurement m on m.measurement_id = lk.id2
  union all
  select a.it, a.iid, 'o'::text, o.observation_id::bigint, o.observation_concept_id,
         o.value_as_concept_id, o.qualifier_concept_id, o.value_as_number, o.value_as_string
  from anc a
  join lk on lk.t1 = a.atb and lk.id1 = a.aid and lk.t2 = 'o'
  join @cdm.observation o on o.observation_id = lk.id2
),
att as (
  select la.it, la.iid, la.t, la.id, la.cid, la.val, la.qual, la.num, la.vs
  from la
  where not exists (select 1 from iso j where j.t = la.t and j.id = la.id)
),
porg as (
  select a.it, a.iid, min(a.val) as organism_concept_id
  from att a
  where a.val in (select concept_id from org)
  group by a.it, a.iid
),
mdrf as (
  select a.it, a.iid
  from att a
  where a.val in (select concept_id from mdr)
     or ((a.cid in (select concept_id from mdr) or a.qual in (select concept_id from mdr))
         and (a.val is null or a.val not in (select concept_id from neg))
         and (a.qual is null or a.qual not in (select concept_id from neg))
         and not (a.val is null and coalesce(a.num, -1) = 0)
         and lower(trim(coalesce(a.vs, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal'))
  union
  select i.t, i.id
  from iso i
  where i.organism_concept_id in (select concept_id from mdr)
     or i.cid in (select concept_id from mdr)
     or i.qual in (select concept_id from mdr)
),
fin as (
  select i.t, i.id, i.person_id, coalesce(i.organism_concept_id, p.organism_concept_id) as organism_concept_id
  from iso i
  left join porg p on p.it = i.t and p.iid = i.id
)
select f.t || f.id::text as isolate_id,
       f.person_id,
       f.organism_concept_id,
       case
         when f.organism_concept_id = 4011683 then 'Escherichia coli'
         when f.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
         when f.organism_concept_id = 4149419 then 'Staphylococcus aureus'
         when f.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
         when f.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
         when f.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when exists (select 1 from mdrf x where x.it = f.t and x.iid = f.id) then 1 else 0 end as mdro
from fin f
