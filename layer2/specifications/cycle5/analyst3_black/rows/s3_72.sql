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
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
col_all as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4280828, 36684426, 36684433, 37157406, 37174492, 37174493, 40488480)
),
col_org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828
  except
  select concept_id from @cdm.concept where concept_id in (4280828, 1243997, 1076330)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (37174492, 37174493)
),
hatt as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select concept_id from @cdm.concept where concept_id in (4214956)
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
ee as (
  select e.episode_id, f.dom, e.event_id
  from @cdm.episode_event e
  join fld f on f.field_concept_id = e.episode_event_field_concept_id
),
lep as (
  select a.dom as d1, a.event_id as id1, b.dom as d2, b.event_id as id2
  from ee a
  join ee b on b.episode_id = a.episode_id
  where not (a.dom = b.dom and a.event_id = b.event_id)
),
crow as (
  select 27 as dom, o.observation_id as id, o.person_id, o.observation_date as d, o.value_as_concept_id as vc
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from col_all)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
  union
  select 19, co.condition_occurrence_id, co.person_id, co.condition_start_date, cast(null as integer)
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from col_all)
),
orow as (
  select 21 as dom, m.measurement_id as id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union
  select 27, o.observation_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from org) or o.value_as_concept_id in (select concept_id from org))
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
hit as (
  select c.person_id, c.d from crow c where c.vc in (select concept_id from org)
  union
  select c.person_id, c.d from crow c
  where (c.dom = 27 and c.id in (select o.observation_id from @cdm.observation o
                                  where o.observation_concept_id in (select concept_id from col_org)))
     or (c.dom = 19 and c.id in (select co.condition_occurrence_id from @cdm.condition_occurrence co
                                  where co.condition_concept_id in (select concept_id from col_org)))
  union
  select o.person_id, o.observation_date from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from col_org)
    and o.observation_concept_id in (select concept_id from hatt)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  union
  select c.person_id, c.d from crow c
  join lnk l on l.d1 = c.dom and l.id1 = c.id
  join orow r on r.dom = l.d2 and r.id = l.id2
  union
  select c.person_id, c.d from crow c
  join lnk l1 on l1.d1 = c.dom and l1.id1 = c.id
  join lnk l2 on l2.d1 = l1.d2 and l2.id1 = l1.id2
  join orow r on r.dom = l2.d2 and r.id = l2.id2
  union
  select c.person_id, c.d from crow c
  join lep e on e.d1 = c.dom and e.id1 = c.id
  join orow r on r.dom = e.d2 and r.id = e.id2
)
select distinct h.person_id
from hit h
join idx i on i.person_id = h.person_id
where h.d between i.index_date - 365 and i.index_date
