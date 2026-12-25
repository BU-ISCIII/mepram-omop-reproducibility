with idx as (
  select p.person_id,
         coalesce(ed.d, lv.d, op.d) as index_date
  from @cdm.person p
  left join (select vo.person_id, min(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              where vo.visit_concept_id in (9203, 262)
              group by vo.person_id) ed on ed.person_id = p.person_id
  left join (select vo.person_id, max(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              group by vo.person_id) lv on lv.person_id = p.person_id
  left join (select opx.person_id, min(opx.observation_period_start_date) as d
               from @cdm.observation_period opx
              group by opx.person_id) op on op.person_id = p.person_id
),
vis as (
  select vo.visit_occurrence_id, vo.visit_start_date
  from @cdm.visit_occurrence vo
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296,
                         45878588, 4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623,
                         42530718, 4032324, 4030249, 40481925, 4129922, 45877986, 4301433, 45878559)
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
),
bld_test as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730,
                                   3007827, 3006673, 3027759, 3024543, 3009171, 1470017, 1469621, 4107893, 1176227)
),
cul_test as (
  select concept_id from bld_test
  union
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3002619, 3024461, 3033740, 3000494, 3042936, 3036944, 3013867, 3011298,
                                   3045560, 3045058, 3046647, 3043578, 4189544)
),
bld_spec as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id
                                    from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 4001225)
),
fld as (
  select t.field_concept_id, t.dom
  from (values (1147138, 21), (1147729, 21), (1147165, 27), (1147762, 27),
               (1147049, 36), (1147822, 36), (1147127, 19), (1147663, 19)) as t(field_concept_id, dom)
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1 as id1, fr.domain_concept_id_2 as d2, fr.fact_id_2 as id2
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2, fr.domain_concept_id_1, fr.fact_id_1
  from @cdm.fact_relationship fr
  union
  select 21, m.measurement_id, f.dom, m.measurement_event_id
  from @cdm.measurement m join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select f.dom, m.measurement_event_id, 21, m.measurement_id
  from @cdm.measurement m join fld f on f.field_concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select f.dom, o.observation_event_id, 27, o.observation_id
  from @cdm.observation o join fld f on f.field_concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
),
bm as (
  select m.measurement_id, m.person_id, m.measurement_concept_id, m.value_as_concept_id, m.value_as_number
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  left join vis v on v.visit_occurrence_id = m.visit_occurrence_id
  where m.measurement_date >= i.index_date
    and coalesce(v.visit_start_date, m.measurement_date) >= i.index_date
    and (m.measurement_concept_id in (select concept_id from bld_test)
         or exists (select 1
                      from lnk l
                      join bld_spec bs on bs.specimen_id = l.id2
                     where l.d1 = 21 and l.id1 = m.measurement_id and l.d2 = 36))
),
iso1 as (
  select b.measurement_id as anchor_id, b.person_id, b.value_as_concept_id as organism_concept_id,
         21 as org_dom, b.measurement_id as org_id
  from bm b
  where b.value_as_concept_id in (select concept_id from org)
),
cul2 as (
  select b.measurement_id, b.person_id
  from bm b
  where b.measurement_concept_id in (select concept_id from cul_test)
    and coalesce(b.value_as_concept_id, 0) not in (select concept_id from org)
    and coalesce(b.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(b.value_as_number, 1) <> 0
),
iso2 as (
  select c.measurement_id as anchor_id, c.person_id,
         case when o.observation_concept_id in (select concept_id from org)
              then o.observation_concept_id else o.value_as_concept_id end as organism_concept_id,
         27 as org_dom, o.observation_id as org_id
  from cul2 c
  join lnk l on l.d1 = 21 and l.id1 = c.measurement_id and l.d2 = 27
  join @cdm.observation o on o.observation_id = l.id2
  where (o.observation_concept_id in (select concept_id from org)
         or o.value_as_concept_id in (select concept_id from org))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and (o.observation_concept_id not in (select concept_id from org)
         or coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
  union
  select c.measurement_id, c.person_id, m2.value_as_concept_id, 21, m2.measurement_id
  from cul2 c
  join lnk l on l.d1 = 21 and l.id1 = c.measurement_id and l.d2 = 21
  join @cdm.measurement m2 on m2.measurement_id = l.id2
  where m2.value_as_concept_id in (select concept_id from org)
    and m2.measurement_id not in (select anchor_id from iso1)
),
iso as (
  select 'bc' || cast(anchor_id as varchar) || '-' || cast(organism_concept_id as varchar) as isolate_id,
         anchor_id, org_dom, org_id
  from iso1
  union
  select 'bc' || cast(anchor_id as varchar) || '-' || cast(organism_concept_id as varchar),
         anchor_id, org_dom, org_id
  from iso2
),
anc as (
  select isolate_id, 21 as dom, anchor_id as id from iso
  union
  select isolate_id, org_dom, org_id from iso
),
mdro_cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (45770553, 37017134, 37018321, 37018324, 37016308, 44806682, 37394537)
  union
  select c.concept_id from @cdm.concept c
  where c.concept_id in (36307673, 1621092, 1988251, 21491103)
),
mflag as (
  select 21 as dom, m.measurement_id as id
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_cs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_cs)
  union
  select 27, o.observation_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdro_cs)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0)
     or o.value_as_concept_id in (select concept_id from mdro_cs)
),
ph_cs as (
  select ca.descendant_concept_id as concept_id, t.ph
  from @cdm.concept_ancestor ca
  join (values (37042456, 1), (37074113, 1), (37052798, 1),
               (37025855, 2), (37060998, 2), (37037161, 2),
               (37042923, 3), (37038447, 4), (37055082, 5),
               (37050543, 6), (37030670, 6), (37022081, 7),
               (37061061, 8), (37048138, 9), (37070099, 10),
               (37071989, 11), (37075895, 12)) as t(anc_id, ph)
    on ca.ancestor_concept_id = t.anc_id
),
res as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4148441, 45878594, 1075633)
),
txt as (
  select 21 as dom, m.measurement_id as id,
         lower(concat_ws(' ', m.measurement_source_value, m.value_source_value)) as t,
         m.value_as_number as num, m.value_as_concept_id as vc,
         lower(trim(coalesce(m.value_source_value, ''))) as vs
  from @cdm.measurement m
  where m.measurement_concept_id = 0
  union all
  select 27, o.observation_id,
         lower(concat_ws(' ', o.observation_source_value, o.value_source_value, o.value_as_string)),
         o.value_as_number, o.value_as_concept_id,
         lower(trim(coalesce(o.value_as_string, o.value_source_value, '')))
  from @cdm.observation o
  where o.observation_concept_id = 0
),
txt_ok as (
  select dom, id, t, num, vs
  from txt
  where coalesce(vc, 0) not in (select concept_id from neg)
    and vs not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'unchecked')
),
phrow as (
  select 21 as dom, m.measurement_id as id, p.ph
  from @cdm.measurement m
  join ph_cs p on p.concept_id = m.measurement_concept_id
  where m.value_as_concept_id in (select concept_id from res)
  union
  select 27, o.observation_id, p.ph
  from @cdm.observation o
  join ph_cs p on p.concept_id = o.observation_concept_id
  where o.value_as_concept_id in (select concept_id from res)
  union
  select dom, id, 4 from txt_ok where t like '%amoxicil%' and t like '%clavul%' and coalesce(num, 1) <> 0
  union
  select dom, id, 5 from txt_ok where t like '%piperacil%' and coalesce(num, 1) <> 0
  union
  select dom, id, 6 from txt_ok where (t like '%ceftriax%' or t like '%cefotax%') and coalesce(num, 1) <> 0
  union
  select dom, id, 7 from txt_ok where t like '%cefepim%' and coalesce(num, 1) <> 0
  union
  select dom, id, 8 from txt_ok where t like '%ceftazid%' and t not like '%avibact%' and coalesce(num, 1) <> 0
  union
  select dom, id, 9 from txt_ok where t like '%ciproflox%' and coalesce(num, 1) <> 0
  union
  select dom, id, 10 from txt_ok where t like '%meropen%' and coalesce(num, 1) <> 0
  union
  select dom, id, 11 from txt_ok where t like '%ceftoloz%' and coalesce(num, 1) <> 0
  union
  select dom, id, 12 from txt_ok where t like '%avibact%' and coalesce(num, 1) <> 0
  union
  select dom, id, 1 from txt_ok where (t like '%ampicil%' or t like '%penicil%') and coalesce(num, 1) <> 0
  union
  select dom, id, 2 from txt_ok where (t like '%meticil%' or t like '%methicil%' or t like '%oxacil%') and coalesce(num, 1) <> 0
  union
  select dom, id, 3 from txt_ok where t like '%vancom%' and coalesce(num, 1) <> 0
  union
  select dom, id, cast(substring(t from '___([0-9]{1,2})') as integer)
  from txt_ok
  where (t like '%phenotyp%' or t like '%fenotip%')
    and t ~ '___[0-9]{1,2}'
    and (num = 1 or vs in ('1', 'checked', 'yes', 'si'))
  union
  select dom, id, cast(num as integer)
  from txt_ok
  where (t like '%phenotyp%' or t like '%fenotip%')
    and t !~ '___[0-9]'
    and num between 1 and 12
    and num = trunc(num)
),
ph_iso as (
  select a.isolate_id, r.ph
  from anc a
  join lnk l on l.d1 = a.dom and l.id1 = a.id
  join phrow r on r.dom = l.d2 and r.id = l.id2
  union
  select a.isolate_id, r.ph
  from anc a
  join lnk l1 on l1.d1 = a.dom and l1.id1 = a.id
  join mflag f on f.dom = l1.d2 and f.id = l1.id2
  join lnk l2 on l2.d1 = f.dom and l2.id1 = f.id
  join phrow r on r.dom = l2.d2 and r.id = l2.id2
)
select distinct p.isolate_id, p.ph as phenotype
from ph_iso p
where p.ph between 1 and 12
