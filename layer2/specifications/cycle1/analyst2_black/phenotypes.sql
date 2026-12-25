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
pos as (
  select unnest(array[9191,45884084,4126681,45877985,4181412,45879438,4188539,45877994,
                      4135944,45879152,4186921,42530751,36032835]) as concept_id
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
flagorg as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4249826
),
bctest as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1092812, 1092738, 4107893)
),
culttest as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1092812, 1092738, 4107893, 4189544, 37046498,
                                3002619, 3024461, 3013867, 3042936, 3033740)
),
bspec as (
  select s.specimen_id from @cdm.specimen s
  where s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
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
bcm as (
  select m.measurement_id, m.person_id, m.value_as_concept_id as v,
         case when m.measurement_concept_id in (select concept_id from culttest) then 1 else 0 end as is_cult
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where m.measurement_date >= i.index_date - 1
    and (m.measurement_concept_id in (select concept_id from bctest)
         or ((m.measurement_concept_id in (select concept_id from culttest)
              or m.value_as_concept_id in (select concept_id from org))
             and exists (select 1 from lnk l join bspec s on s.specimen_id = l.i2
                         where l.d1 = 21 and l.i1 = m.measurement_id and l.d2 = 36)))
),
bpos as (
  select b.measurement_id, b.person_id, b.v from bcm b
  where (b.v in (select concept_id from pos) and b.is_cult = 1)
     or (b.v in (select concept_id from org)
         and (b.v not in (select concept_id from flagorg) or b.is_cult = 1))
),
ofact as (
  select 21 as dom, m.measurement_id as id, m.value_as_concept_id as organism
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
    and m.value_as_concept_id not in (select concept_id from flagorg)
  union all
  select 27, o.observation_id,
         case when o.value_as_concept_id in (select concept_id from org)
               and o.value_as_concept_id not in (select concept_id from flagorg)
              then o.value_as_concept_id else o.observation_concept_id end
  from @cdm.observation o
  where (o.value_as_concept_id in (select concept_id from org)
         and o.value_as_concept_id not in (select concept_id from flagorg))
     or (o.observation_concept_id in (select concept_id from org)
         and o.observation_concept_id not in (select concept_id from flagorg)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0)
),
iso as (
  select 'M' || b.measurement_id as isolate_id, b.person_id, b.v as organism,
         21 as dom, b.measurement_id as id, null::bigint as parent
  from bpos b
  where b.v in (select concept_id from org)
  union all
  select case when f.dom = 21 then 'M' else 'O' end || f.id, b.person_id, f.organism,
         f.dom, f.id, b.measurement_id
  from bpos b
  join lnk l on l.d1 = 21 and l.i1 = b.measurement_id
  join ofact f on f.dom = l.d2 and f.id = l.i2
  where b.v in (select concept_id from pos)
  union all
  select 'O' || o.observation_id, o.person_id, f.organism, 27, o.observation_id, null::bigint
  from ofact f
  join @cdm.observation o on f.dom = 27 and o.observation_id = f.id
  join idx i on i.person_id = o.person_id
  join lnk l on l.d1 = 27 and l.i1 = o.observation_id and l.d2 = 36
  join bspec s on s.specimen_id = l.i2
  where o.observation_date >= i.index_date - 1
  union all
  select 'M' || b.measurement_id, b.person_id, 0, 21, b.measurement_id, null::bigint
  from bpos b
  where b.v in (select concept_id from pos)
    and not exists (select 1 from lnk l join ofact f on f.dom = l.d2 and f.id = l.i2
                    where l.d1 = 21 and l.i1 = b.measurement_id)
    and not exists (select 1 from lnk l1
                    join lnk l2 on l2.d1 = 36 and l2.i1 = l1.i2
                    join ofact f on f.dom = l2.d2 and f.id = l2.i2
                    where l1.d1 = 21 and l1.i1 = b.measurement_id and l1.d2 = 36)
),
anc0 as (
  select isolate_id, dom, id from iso
  union
  select isolate_id, 21, parent from iso where parent is not null
),
sp as (
  select a.isolate_id, l.i2 as specimen_id
  from anc0 a join lnk l on l.d1 = a.dom and l.i1 = a.id and l.d2 = 36
),
sp1 as (
  select specimen_id from sp group by specimen_id having count(distinct isolate_id) = 1
),
anc as (
  select isolate_id, dom, id from anc0
  union
  select sp.isolate_id, 36, sp.specimen_id from sp join sp1 on sp1.specimen_id = sp.specimen_id
),
mdrset as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 37016308)
  union
  select unnest(array[36307673, 1621092, 36304673])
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
),
bad as (
  select concept_id from neg
  union
  select unnest(array[4038110,36210475,4307105,45884178,4043352,45881795,4122854,4223437,
                      4120896,4225195,45879260])
),
pmap as (
  select v.ph, ca.descendant_concept_id as concept_id
  from (values (1,37042456),(1,40657747),(1,37074113),(1,40657990),(1,37052798),(1,40657986),
               (1,4253018),(1,37118023),
               (2,37060998),(2,40657946),(2,37025855),(2,40657979),(2,4019195),(2,36716392),(2,37017617),
               (3,37042923),(3,40658078),(3,4034133),(3,4225532),(3,4249133),
               (4,37038447),(4,40657742),
               (5,37055082),(5,40657994),
               (6,37050543),(6,40657820),(6,37030670),(6,40657795),
               (7,37022081),(7,40657783),
               (8,37061061),(8,40657813),
               (9,37048138),(9,40657836),
               (10,37070099),(10,40657944),
               (11,37071989),(11,40657818),
               (12,37075895),(12,40657810)) as v(ph, anc)
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = v.anc
),
pfact as (
  select 21 as dom, m.measurement_id as id, p.ph
  from @cdm.measurement m join pmap p on p.concept_id = m.measurement_concept_id
  where coalesce(m.value_as_concept_id, 0) not in (select concept_id from bad)
  union
  select 21, m.measurement_id, p.ph
  from @cdm.measurement m join pmap p on p.concept_id = m.value_as_concept_id
  union
  select 27, o.observation_id, p.ph
  from @cdm.observation o join pmap p on p.concept_id = o.observation_concept_id
  where coalesce(o.value_as_concept_id, 0) not in (select concept_id from bad)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from bad)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in
        ('0','no','n','false','negative','absent','unknown','s','i','susceptible','sensitive','intermediate')
  union
  select 27, o.observation_id, p.ph
  from @cdm.observation o join pmap p on p.concept_id = o.value_as_concept_id
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from bad)
),
cand as (
  select a.isolate_id, l.d2 as dom, l.i2 as id
  from anc a join lnk l on l.d1 = a.dom and l.i1 = a.id
  union
  select a.isolate_id, l2.d2, l2.i2
  from anc a
  join lnk l on l.d1 = a.dom and l.i1 = a.id
  join mfact f on f.dom = l.d2 and f.id = l.i2
  join lnk l2 on l2.d1 = f.dom and l2.i1 = f.id
)
select distinct c.isolate_id, p.ph as phenotype
from cand c
join pfact p on p.dom = c.dom and p.id = c.id
where not exists (select 1 from iso s where s.dom = c.dom and s.id = c.id)
