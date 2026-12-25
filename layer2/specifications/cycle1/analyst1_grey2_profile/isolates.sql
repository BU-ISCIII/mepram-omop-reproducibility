-- isolates.sql: blood culture isolates of the index ED episode (items 93-98); G2, G6-G10; revision 3: 3009171 Fungus identified in Blood by Culture added to the blood cultures, MDRO concepts removed from the organism set (G7, G8 revised)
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
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
),
dom(dom_id, tbl) as (
  values (21, 'measurement'), (27, 'observation'), (36, 'specimen'), (19, 'condition_occurrence'),
         (10, 'procedure_occurrence'), (13, 'drug_exposure'), (17, 'device_exposure'),
         (8, 'visit_occurrence'), (32527, 'episode')
),
lnk as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         lower(split_part(fc.concept_name, '.', 1)) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m
  join @cdm.concept fc on fc.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation'::text, o.observation_id::bigint,
         lower(split_part(fc.concept_name, '.', 1)), o.observation_event_id::bigint
  from @cdm.observation o
  join @cdm.concept fc on fc.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select d1.tbl::text, fr.fact_id_1::bigint, d2.tbl::text, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  join dom d1 on d1.dom_id = fr.domain_concept_id_1
  join dom d2 on d2.dom_id = fr.domain_concept_id_2
),
lnk2 as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
),
blood_spec as (
  select s.specimen_id::bigint as specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
culture as (
  select m.measurement_id::bigint as measurement_id, m.person_id, m.measurement_date,
         m.visit_occurrence_id, m.value_as_concept_id
  from @cdm.measurement m
  where m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (4107893, 3023368, 3005745, 3006673, 3009171))
     or (m.measurement_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca
          where ca.ancestor_concept_id in (3002619, 3024461, 3013867, 3042936, 4189544, 4016945))
         and exists (
          select 1 from lnk2 l
          join blood_spec b on b.specimen_id = l.id2
          where l.t1 = 'measurement' and l.id1 = m.measurement_id and l.t2 = 'specimen'))
),
ep_culture as (
  select c.measurement_id, c.person_id, c.value_as_concept_id
  from culture c
  join idx i on i.person_id = c.person_id
  left join @cdm.visit_occurrence v on v.visit_occurrence_id = c.visit_occurrence_id
  where coalesce(v.visit_start_date, c.measurement_date) >= i.index_date
),
org_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, m.value_as_concept_id as organism_concept_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.value_as_concept_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
  union all
  select 'observation'::text, o.observation_id::bigint, o.observation_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
),
iso as (
  select 'm' || c.measurement_id::text as isolate_id, c.person_id,
         c.value_as_concept_id as organism_concept_id,
         c.measurement_id as mid, 'measurement'::text as ot, c.measurement_id as oid
  from ep_culture c
  where c.value_as_concept_id in (select concept_id from org)
  union all
  select 'm' || c.measurement_id::text || '-' || r.t || r.id::text, c.person_id,
         r.organism_concept_id, c.measurement_id, r.t, r.id
  from ep_culture c
  join lnk2 l on l.t1 = 'measurement' and l.id1 = c.measurement_id
  join org_rec r on r.t = l.t2 and r.id = l.id2
  where c.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438, 45877737)
    and not (r.t = 'measurement' and r.id in (
          select e.measurement_id from ep_culture e
          where e.value_as_concept_id in (select concept_id from org)))
  union all
  select 'm' || c.measurement_id::text, c.person_id, null::integer,
         c.measurement_id, 'measurement'::text, c.measurement_id
  from ep_culture c
  where c.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438, 45877737)
    and not exists (
          select 1 from lnk2 l
          join org_rec r on r.t = l.t2 and r.id = l.id2
          where l.t1 = 'measurement' and l.id1 = c.measurement_id)
),
iso1 as (
  select distinct on (isolate_id) isolate_id, person_id, organism_concept_id, mid, ot, oid
  from iso
  order by isolate_id, organism_concept_id
),
mdro_val as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (36307673, 1621092)
),
mdro_attr as (
  select concept_id from mdro_val
  union
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (1988251, 21491103, 3032808, 3034634, 3035240)
),
mdro_rec as (
  select 'measurement'::text as t, m.measurement_id::bigint as id
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_attr)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_val)
  union
  select 'observation'::text, o.observation_id::bigint
  from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from mdro_attr)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0)
         or (o.value_as_concept_id in (select concept_id from mdro_val)
             and o.observation_concept_id not in (40481925, 4189457, 4166732, 4168192)))
),
iso_mdro as (
  select i.isolate_id
  from iso1 i
  where i.organism_concept_id in (select concept_id from mdro_val)
     or exists (select 1 from mdro_rec r where r.t = 'measurement' and r.id = i.mid)
     or exists (
          select 1 from lnk2 l
          join mdro_rec r on r.t = l.t2 and r.id = l.id2
          where (l.t1 = 'measurement' and l.id1 = i.mid)
             or (l.t1 = i.ot and l.id1 = i.oid))
),
sp as (
  select ca.ancestor_concept_id as sp_id, ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4011683, 4209452, 4149419, 4198675, 4321152, 4166716)
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4011683) then 'Escherichia coli'
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4209452) then 'Klebsiella pneumoniae'
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4149419) then 'Staphylococcus aureus'
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4198675) then 'Pseudomonas aeruginosa'
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4321152) then 'Streptococcus pneumoniae'
         when i.organism_concept_id in (select concept_id from sp where sp_id = 4166716) then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when i.isolate_id in (select isolate_id from iso_mdro) then 1 else 0 end as mdro
from iso1 i
