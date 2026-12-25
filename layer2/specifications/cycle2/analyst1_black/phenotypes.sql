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
iso as (
  select b.measurement_id as isolate_id, b.person_id
  from bcm b
  where b.value_as_concept_id in (select concept_id from org)
  union all
  select b.measurement_id, b.person_id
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
ph as (
  select c.concept_id, x.ph
  from @cdm.concept c
  join (values
          (1, 'ampicillin [susceptibility]%'), (1, 'penicillin [susceptibility]%'), (1, 'penicillin g [susceptibility]%'),
          (2, 'methicillin [susceptibility]%'), (2, 'oxacillin [susceptibility]%'), (2, 'cefoxitin [susceptibility]%'),
          (3, 'vancomycin [susceptibility]%'),
          (4, 'amoxicillin+clavulanate [susceptibility]%'),
          (5, 'piperacillin+tazobactam [susceptibility]%'),
          (6, 'ceftriaxone [susceptibility]%'), (6, 'cefotaxime [susceptibility]%'),
          (7, 'cefepime [susceptibility]%'),
          (8, 'ceftazidime [susceptibility]%'),
          (9, 'ciprofloxacin [susceptibility]%'),
          (10, 'meropenem [susceptibility]%'),
          (11, 'ceftolozane+tazobactam [susceptibility]%'),
          (12, 'ceftazidime+avibactam [susceptibility]%')
       ) as x(ph, pat) on lower(c.concept_name) like x.pat
  where c.vocabulary_id = 'LOINC'
),
srow as (
  select 21 as dom, m.measurement_id::bigint as id, p.ph
  from @cdm.measurement m join ph p on p.concept_id = m.measurement_concept_id
  where m.value_as_concept_id in (4148441, 45878594)
)
select a.isolate_id, s.ph as phenotype
from anc a join srow s on s.dom = a.dom and s.id = a.id
union
select a.isolate_id, s.ph
from anc a
join lnk l on l.da = a.dom and l.ia = a.id
join srow s on s.dom = l.db and s.id = l.ib
