with ed as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = v.visit_concept_id
  where ca.ancestor_concept_id in (9203, 262)
  group by v.person_id
),
av as (
  select v.person_id, min(v.visit_start_date) as d
  from @cdm.visit_occurrence v
  group by v.person_id
),
obp as (
  select op.person_id, min(op.observation_period_start_date) as d
  from @cdm.observation_period op
  group by op.person_id
),
idx as (
  select p.person_id, coalesce(ed.d, av.d, obp.d) as index_date
  from @cdm.person p
  left join ed on ed.person_id = p.person_id
  left join av on av.person_id = p.person_id
  left join obp on obp.person_id = p.person_id
),
neg(concept_id) as (values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4253629), (4124462), (45878582), (45878588), (4272339), (45880729), (763692), (45876662), (4118638), (45884119), (4301433), (45878559), (4129922), (45877986), (4139623), (4069590), (45884153)),
hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
),
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4170143, 255848, 81902, 4028062, 3655135, 195856, 192956, 201093, 4320030, 435613, 4258835, 42537216, 72410, 141663, 4262590, 4028265, 4119460, 4193988, 4129391, 4200518, 4028070, 4207307, 4044878, 4283893, 4226263, 4328373)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 4280828, 1243997)
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from inf)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
union
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from inf)
  and c.condition_start_date < i.index_date
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from inf)
  and o.observation_date < i.index_date
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, 'x'))) not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none', 'unknown', 'not detected')
