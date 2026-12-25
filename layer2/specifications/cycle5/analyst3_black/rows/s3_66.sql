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
hatt as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select concept_id from @cdm.concept where concept_id in (4214956)
),
pv as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4175297, 255848, 4238808, 4028062, 196152, 4326255, 3655135, 195856, 81902, 194997,
    4028265, 4119460, 201093, 4320030, 4029043, 435613, 4029803, 133547, 133566, 44810826, 44810827, 44810828,
    44811383, 4028070, 435785, 378143, 40480849, 4181811, 43021283, 42537216, 42537043, 4258835, 4181583, 4044878,
    4208784, 372328, 4283893, 4226263, 4234533, 374655, 4214374, 72410, 4262590, 4308690, 4129391, 199067, 4021397,
    4302765, 4102318, 4063697, 4193988, 4327875, 44790687, 4328373)
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (439727, 194984)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (201901)
  union
  select concept_id from @cdm.concept where concept_id in (432250, 432545)
),
minf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37016308, 44806682, 37394537, 761972, 40486500)
),
mdro_cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (45770553, 37017134, 37018321, 37018324, 37016308, 44806682, 37394537)
  union
  select concept_id from @cdm.concept where concept_id in (36307673, 1621092, 1988251, 21491103)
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
syn as (
  select 19 as dom, co.condition_occurrence_id as id, co.person_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from pv)
    and co.condition_start_date < i.index_date
  union
  select 27, o.observation_id, o.person_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where o.observation_concept_id in (select concept_id from pv)
    and o.observation_date < i.index_date
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
  union
  select 27, o.observation_id, o.person_id
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from pv)
    and o.observation_concept_id in (select concept_id from hatt)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
mflag as (
  select 21 as dom, m.measurement_id as id, m.measurement_date as d
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_cs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_cs)
  union
  select 27, o.observation_id, o.observation_date
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdro_cs)
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0
         and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none'))
     or (o.value_as_concept_id in (select concept_id from mdro_cs)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg))
  union
  select 19, co.condition_occurrence_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from minf)
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from minf)
  and co.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from minf)
  and o.observation_date < i.index_date
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from minf)
  and o.observation_concept_id in (select concept_id from hatt)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select s.person_id
from syn s
join mflag f on f.dom = s.dom and f.id = s.id
union
select s.person_id
from syn s
join lnk l on l.d1 = s.dom and l.id1 = s.id
join mflag f on f.dom = l.d2 and f.id = l.id2
union
select s.person_id
from syn s
join lnk l1 on l1.d1 = s.dom and l1.id1 = s.id
join lnk l2 on l2.d1 = l1.d2 and l2.id1 = l1.id2
join mflag f on f.dom = l2.d2 and f.id = l2.id2
union
select s.person_id
from syn s
join idx i on i.person_id = s.person_id
join lep e on e.d1 = s.dom and e.id1 = s.id
join mflag f on f.dom = e.d2 and f.id = e.id2
where f.d < i.index_date
