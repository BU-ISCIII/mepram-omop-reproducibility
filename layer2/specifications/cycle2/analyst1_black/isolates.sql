with ev as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ev e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
epv as (
  select v.person_id, v.visit_occurrence_id
  from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id
  where v.visit_start_date >= i.index_date
     or v.visit_occurrence_id in (select e.visit_occurrence_id from ev e)
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
fld as (
  select c.concept_id,
         case split_part(c.concept_name, '.', 1) when 'measurement' then 21 when 'observation' then 27 else 36 end as dom
  from @cdm.concept c
  where c.vocabulary_id = 'CDM'
    and c.concept_name in ('measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id')
),
lnk as (
  select fr.domain_concept_id_1 as da, fr.fact_id_1::bigint as ia, fr.domain_concept_id_2 as db, fr.fact_id_2::bigint as ib
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2::bigint, fr.domain_concept_id_1, fr.fact_id_1::bigint
  from @cdm.fact_relationship fr
  union
  select 21, m.measurement_id::bigint, f.dom, m.measurement_event_id::bigint
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select f.dom, m.measurement_event_id::bigint, 21, m.measurement_id::bigint
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id::bigint, f.dom, o.observation_event_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select f.dom, o.observation_event_id::bigint, 27, o.observation_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632
),
pos as (
  select unnest(array[9191, 45884084, 4126681, 45877985, 4188539, 45877994, 4181412, 45879438]) as concept_id
),
bspec as (
  select s.specimen_id::bigint as specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
     or s.specimen_concept_id = 4001225
),
bct as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4107893
  union
  select unnest(array[4107893, 3023368, 3005745, 3006673, 3009171, 1469621, 1470017, 3004730, 3007827, 3017348,
                      3017879, 3024543, 3027095, 3027759, 3049876, 3053320, 1175306, 1175374, 1176227])
),
gct as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4189544, 4016945)
  union
  select unnest(array[3002619, 3024461, 3013867, 3011298, 3000494, 3042936, 3036944, 3000372, 3045560, 3045058,
                      3046647, 3043578, 3044420, 3046136, 3043867, 3013607, 3011033, 3014948, 21491103])
),
bcm as (
  select m.measurement_id::bigint as measurement_id, m.person_id, m.value_as_concept_id
  from @cdm.measurement m join idx i on i.person_id = m.person_id
  where (m.value_as_concept_id in (select concept_id from org) or m.value_as_concept_id in (select concept_id from pos))
    and (m.measurement_concept_id in (select concept_id from bct)
         or (m.measurement_concept_id in (select concept_id from gct)
             and exists (select 1 from lnk l join bspec b on b.specimen_id = l.ib
                         where l.da = 21 and l.ia = m.measurement_id and l.db = 36)))
    and (m.visit_occurrence_id in (select e.visit_occurrence_id from epv e where e.person_id = m.person_id)
         or (m.visit_occurrence_id is null and m.measurement_date >= i.index_date - 1))
),
lorg as (
  select 27 as dom, o.observation_id::bigint as id,
         case when o.observation_concept_id in (select concept_id from org) then o.observation_concept_id
              else o.value_as_concept_id end as oc
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
     or o.value_as_concept_id in (select concept_id from org)
  union all
  select 21, m.measurement_id::bigint, m.value_as_concept_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
),
iso as (
  select b.measurement_id as isolate_id, b.person_id, b.value_as_concept_id as organism_concept_id
  from bcm b
  where b.value_as_concept_id in (select concept_id from org)
  union all
  select b.measurement_id, b.person_id,
         coalesce(
           (select min(lo.oc) from lnk l join lorg lo on lo.dom = l.db and lo.id = l.ib
            where l.da = 21 and l.ia = b.measurement_id),
           (select min(lo.oc) from lnk l1
              join lnk l2 on l2.da = 36 and l2.ia = l1.ib
              join lorg lo on lo.dom = l2.db and lo.id = l2.ib
            where l1.da = 21 and l1.ia = b.measurement_id and l1.db = 36),
           0)
  from bcm b
  where b.value_as_concept_id in (select concept_id from pos)
    and not exists (select 1 from bcm b2
                    where b2.person_id = b.person_id and b2.value_as_concept_id in (select concept_id from org))
),
anc as (
  select i.isolate_id, 21 as dom, i.isolate_id as id from iso i
  union
  select i.isolate_id, l.db, l.ib
  from iso i join lnk l on l.da = 21 and l.ia = i.isolate_id
  where l.db in (21, 27)
     or (l.db = 36 and 1 = (select count(*) from lnk l3 join iso i3 on l3.ia = i3.isolate_id
                            where l3.da = 21 and l3.db = 36 and l3.ib = l.ib))
),
mset as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
  union
  select unnest(array[37017134, 45770553, 37018321, 36307673, 1621092, 1988251, 21491103])
),
mrow as (
  select 27 as dom, o.observation_id::bigint as id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from mset)
     or (o.observation_concept_id in (select concept_id from mset)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0
         and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected'))
  union all
  select 21, m.measurement_id::bigint
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from mset)
     or (m.measurement_concept_id in (select concept_id from mset)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case
         when i.organism_concept_id = 4011683 then 'Escherichia coli'
         when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
         when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
         when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
         when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
         when i.organism_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                        where ca.ancestor_concept_id = 4166716)
              or i.organism_concept_id = 4166716 then 'Other Enterobacterales'
         else 'Other bacteria'
       end as aetiology,
       case when exists (
              select 1 from anc a
              where a.isolate_id = i.isolate_id
                and (exists (select 1 from mrow r where r.dom = a.dom and r.id = a.id)
                     or exists (select 1 from lnk l join mrow r on r.dom = l.db and r.id = l.ib
                                where l.da = a.dom and l.ia = a.id)))
            then 1 else 0 end as mdro
from iso i
