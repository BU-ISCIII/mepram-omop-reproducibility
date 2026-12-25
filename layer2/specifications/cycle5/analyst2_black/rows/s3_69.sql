with recursive
vis as (select v.person_id, v.visit_occurrence_id, v.visit_start_date, row_number() over (partition by v.person_id order by case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (9203, 262)) then 0 else 1 end, v.visit_start_date, v.visit_occurrence_id) as rn from @cdm.visit_occurrence v),
ed as (select p.person_id, v.visit_occurrence_id as ed_visit, coalesce(v.visit_start_date, (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p left join vis v on v.person_id = p.person_id and v.rn = 1),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
h as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204),
hn as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (1340204, 40481925, 4030249, 4032324)),
pi as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (81902, 4028389, 255848, 4175297, 4170143, 4028062, 196152, 3655135, 195856, 192956, 4098128, 4028265, 4119460, 201093, 4320030, 435613, 4299470, 4028070, 435785, 4181811, 42537216, 1077006, 4258835, 43021283, 4044878, 4181583, 4283893, 4226263, 4234533, 72410, 4180167, 4193176, 4193182, 4193988, 4075295, 4021397, 4302765, 4062133, 199067, 4200518, 4331670, 4328373)
  union select 432250
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4291005),
car as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828),
org as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except select x from (values (45770553), (37017134)) v(x)),
fld as (select concept_id, case split_part(concept_name, '.', 1) when 'measurement' then 'M' when 'observation' then 'O' when 'specimen' then 'S' else 'C' end as t
  from @cdm.concept where vocabulary_id = 'CDM' and concept_name in ('measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id', 'condition_occurrence.condition_occurrence_id')),
dm(domain_concept_id, t) as (values (21, 'M'), (27, 'O'), (36, 'S'), (19, 'C')),
e0 as (
  select 'M'::text as t1, m.measurement_id::bigint as id1, f.t::text as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id where m.measurement_event_id is not null
  union all
  select 'O', o.observation_id, f.t, o.observation_event_id
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id where o.observation_event_id is not null
  union all
  select a.t, fr.fact_id_1, b.t, fr.fact_id_2
  from @cdm.fact_relationship fr join dm a on a.domain_concept_id = fr.domain_concept_id_1 join dm b on b.domain_concept_id = fr.domain_concept_id_2
  union all
  select 'E', ee.episode_id, f.t, ee.event_id
  from @cdm.episode_event ee join fld f on f.concept_id = ee.episode_event_field_concept_id),
lnk as (select t1, id1, t2, id2 from e0 union select t2, id2, t1, id1 from e0),
cr as (select 'O'::text as t, o.observation_id::bigint as id, o.person_id, o.observation_date as d, o.observation_concept_id as c, o.value_as_concept_id as v
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg) and o.value_as_number is distinct from 0),
og as (
  select 'M'::text as t, m.measurement_id::bigint as id, m.person_id, m.measurement_date as d, m.visit_occurrence_id as vo
  from @cdm.measurement m where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'O', o.observation_id, o.person_id, o.observation_date, o.visit_occurrence_id from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from org)
    and o.observation_concept_id not in (select concept_id from hn)
    and o.observation_concept_id not in (select concept_id from car)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)),
pr as (
  select 'C'::text as t, co.condition_occurrence_id::bigint as id from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from pi)
  union all
  select 'O', o.observation_id from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and (o.observation_concept_id in (select concept_id from pi)
      or (o.observation_concept_id in (select concept_id from h) and o.value_as_concept_id in (select concept_id from pi)))),
rc(t0, id0, t, id, n) as (
  select t, id, t, id, 0 from og
  union
  select rc.t0, rc.id0, l.t2, l.id2, rc.n + 1 from rc join lnk l on l.t1 = rc.t and l.id1 = rc.id where rc.n < 4)
select cr.person_id from cr
where cr.v in (select concept_id from org) or cr.c not in (4280828, 1243997, 1243842)
union
select og.person_id from og
where exists (select 1 from rc join cr on cr.t = rc.t and cr.id = rc.id where rc.t0 = og.t and rc.id0 = og.id)
union
select og.person_id from og join ed on ed.person_id = og.person_id
where og.d < ed.index_date and not coalesce(og.vo = ed.ed_visit, false)
  and not exists (select 1 from rc join pr on pr.t = rc.t and pr.id = rc.id where rc.t0 = og.t and rc.id0 = og.id)
