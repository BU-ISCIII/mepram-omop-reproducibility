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
fd (field_id, dom) as (
  values (1147138, 21), (1147729, 21), (1147165, 27), (1147762, 27), (1147049, 36), (1147822, 36),
         (1147127, 19), (1147663, 19), (1147082, 10), (1147810, 10), (1147094, 13), (1147707, 13),
         (1147115, 17), (1147693, 17)
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1::bigint as f1,
         fr.domain_concept_id_2 as d2, fr.fact_id_2::bigint as f2
  from @cdm.fact_relationship fr
  union all
  select 21, m.measurement_id::bigint, fd.dom, m.measurement_event_id::bigint
  from @cdm.measurement m join fd on fd.field_id = m.meas_event_field_concept_id
  union all
  select fd.dom, m.measurement_event_id::bigint, 21, m.measurement_id::bigint
  from @cdm.measurement m join fd on fd.field_id = m.meas_event_field_concept_id
  union all
  select 27, o.observation_id::bigint, fd.dom, o.observation_event_id::bigint
  from @cdm.observation o join fd on fd.field_id = o.obs_event_field_concept_id
  union all
  select fd.dom, o.observation_event_id::bigint, 27, o.observation_id::bigint
  from @cdm.observation o join fd on fd.field_id = o.obs_event_field_concept_id
),
mo as (
  select 21 as dom, m.measurement_id::bigint as rid, m.person_id, m.measurement_date as d,
         m.measurement_concept_id as c, m.value_as_concept_id as v
  from @cdm.measurement m
  union all
  select 27, o.observation_id::bigint, o.person_id, o.observation_date,
         o.observation_concept_id, o.value_as_concept_id
  from @cdm.observation o
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4259632
),
bspec as (
  select l.d1, l.f1
  from lnk l join @cdm.specimen s on s.specimen_id = l.f2
  where l.d2 = 36
    and s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
bc as (
  select x.* from mo x join idx i on i.person_id = x.person_id
  where x.d >= i.index_date - 7
    and (x.c in (select descendant_concept_id from @cdm.concept_ancestor
                 where ancestor_concept_id in (4107893, 3023368, 3005745, 3006673))
         or (x.c in (select descendant_concept_id from @cdm.concept_ancestor
                     where ancestor_concept_id in (4189544, 4016945, 3002619, 3024461, 3033740,
                                                   3013867, 3042936, 46235829))
             and exists (select 1 from bspec b where b.d1 = x.dom and b.f1 = x.rid)))
),
lorg as (
  select l.d1, l.f1, min(y.v) as org_id
  from lnk l join mo y on y.dom = l.d2 and y.rid = l.f2
  where y.v in (select concept_id from org)
  group by l.d1, l.f1
),
iso0 as (
  select b.person_id from bc b where b.v in (select concept_id from org)
  union
  select b.person_id
  from bc b left join lorg lo on lo.d1 = b.dom and lo.f1 = b.rid
  where b.v in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994,
                36032835, 44803518, 4135944, 45879152)
     or (coalesce(b.v, 0) = 0 and lo.org_id is not null)
),
bac as (
  select co.person_id
  from @cdm.condition_occurrence co join idx i on i.person_id = co.person_id
  where co.condition_start_date >= i.index_date - 7
    and co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                    where ancestor_concept_id in (132736, 4202922))
),
bcp as (
  select person_id from iso0
  union
  select person_id from bac
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 9190, 45880296, 4132135, 45884086, 4253629,
    45878588, 4124462, 45878582, 4272339, 45880729, 4139623, 42530718, 4129922, 45877986, 4301433,
    45878559, 4294169, 45882470, 4069590, 45884153, 4189457, 40481925, 4166732, 4030249, 4032324,
    4038110, 36210475]) as concept_id
),
sepcs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 196236
),
sep as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sepcs)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sepcs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative',
        'negativo', 'absent', 'ausente', 'not detected', 'not present', 'none', 'unknown', 'desconocido')
  union
  select o.person_id from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from sepcs)
    and o.observation_concept_id in (4160001, 46234706, 3009860)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sep s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcp b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
