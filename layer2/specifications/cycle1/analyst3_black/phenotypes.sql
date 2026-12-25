with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
epi as (select v.visit_occurrence_id from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id where v.visit_start_date >= i.index_date),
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
cul as (
  select 'm'::text as t, m.measurement_id::bigint as id, m.person_id, m.measurement_concept_id as cid,
         m.value_as_concept_id as val, m.measurement_date as dt, m.visit_occurrence_id as vid
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bcn)
     or m.measurement_concept_id in (select concept_id from gcu)
  union all
  select 'o'::text, o.observation_id::bigint, o.person_id, o.observation_concept_id,
         o.value_as_concept_id, o.observation_date, o.visit_occurrence_id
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
  select c.t, c.id, c.person_id, c.val
  from cul c
  join idx i on i.person_id = c.person_id
  where (c.vid in (select visit_occurrence_id from epi) or (c.vid is null and c.dt >= i.index_date))
    and (c.cid in (select concept_id from bcn)
         or exists (select 1 from lk join spec s on s.t = lk.t2 and s.id = lk.id2
                    where lk.t1 = c.t and lk.id1 = c.id))
),
iso_org as (
  select b.t, b.id, b.person_id from bc b
  where b.val in (select concept_id from org)
),
iso as (
  select t, id, person_id from iso_org
  union all
  select b.t, b.id, b.person_id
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
         m.value_as_concept_id as val, m.value_as_number as num, m.value_source_value as vs
  from anc a
  join lk on lk.t1 = a.atb and lk.id1 = a.aid and lk.t2 = 'm'
  join @cdm.measurement m on m.measurement_id = lk.id2
  union all
  select a.it, a.iid, 'o'::text, o.observation_id::bigint, o.observation_concept_id,
         o.value_as_concept_id, o.value_as_number, o.value_as_string
  from anc a
  join lk on lk.t1 = a.atb and lk.id1 = a.aid and lk.t2 = 'o'
  join @cdm.observation o on o.observation_id = lk.id2
),
att as (
  select la.it, la.iid, la.t, la.id, la.cid, la.val, la.num, la.vs
  from la
  where not exists (select 1 from iso j where j.t = la.t and j.id = la.id)
),
sus as (
  select unnest(array[3009403,3017595,3000382,3965379,3016774,3008680,3022441,3025242,3006884,3022767,36203280,36203281,3024831,3023307,3001613,3007022,3007572,3025868,3025125,3028386,3019076,3028088,3026953,3024332]) as concept_id, 1 as phenotype
  union all
  select unnest(array[3009016,3026224,37020639,3019287,3025381,3024562,3012758,3004705,3003906,3037748,3014197,3018584,3007535,3023852,1469645,3003775,3000920,3966206,3000520,3023469,3002685]), 2
  union all
  select unnest(array[3014271,3008504,37020780,3005004,3022591,3018088,3013209,3014578]), 3
  union all
  select unnest(array[3035366,3037262,3020698,3966011,3002503,3023414,3011780,3037789,1259479]), 4
  union all
  select unnest(array[3022324,3016242,3037809,3965804,3010745,3010208,3021874]), 5
  union all
  select unnest(array[3025361,3022747,3036199,3965018,3005882,3034442,3033909,3013375,3029983,40758320,3015807,3008974,3027141,3005233,3033631,3965197,3029356,3022270,3019000,3010262,3041239,40758319,3007051,3007552]), 6
  union all
  select unnest(array[3006072,3009314,3001896,3964664,3030004,3008912,3015164,3009847,40761513,3016949,3016109]), 7
  union all
  select unnest(array[3024521,3038086,3019686,3965221,40761799,3037549,3023718,3033465]), 8
  union all
  select unnest(array[3023143,3020153,3022062,3966066,3019020,3010007,3010078,3020131,1260061]), 9
  union all
  select unnest(array[3009196,3006122,3001052,3965280,3007224,3008324,3026519,1259838,36203278]), 10
  union all
  select unnest(array[43533627,43533672,36304164,3965456,43533649]), 11
  union all
  select unnest(array[43533628,43533673,36306019,3966431,43533650]), 12
),
rpos as (
  select unnest(array[4148441, 45878594]) as concept_id
  union
  select concept_id from pos
)
select distinct a.it || a.iid::text as isolate_id, s.phenotype
from att a
join sus s on s.concept_id = a.cid
where a.val in (select concept_id from rpos)
   or ((a.val is null or a.val = 0)
       and a.num is null
       and lower(trim(coalesce(a.vs, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal','s','susceptible','sensitive','i','intermediate','sdd','susceptible-dose dependent','susceptible dose dependent'))
