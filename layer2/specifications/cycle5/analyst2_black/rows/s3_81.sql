with vis as (select v.person_id, v.visit_start_date, row_number() over (partition by v.person_id order by case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (9203, 262)) then 0 else 1 end, v.visit_start_date, v.visit_occurrence_id) as rn from @cdm.visit_occurrence v),
ed as (select p.person_id, coalesce(v.visit_start_date, (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p left join vis v on v.person_id = p.person_id and v.rn = 1),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
hx as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (1340204, 40481925, 4030249, 4032324)),
cs as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (81902, 4028389, 255848, 4175297, 4028062, 196152, 3655135, 195856, 192956, 4098128, 201093, 4320030, 435613, 4299470, 4181811, 42537216, 1077006, 4181583, 4044878, 4283893, 4226263, 4234533, 4028265, 4119460, 72410, 4180167, 4178815, 43021259, 4028070, 4207307, 435785, 4193182, 4075295, 4021397, 4302765, 4062133, 199067, 4200518)
  union select x from (values (4170143), (4258835), (43021283), (4193176), (4193988)) v(x)
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (132797, 196236, 132736, 4291005)),
ev as (
  select co.person_id, co.condition_start_date as d from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from cs)
  union all
  select o.person_id, o.observation_date from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from cs) and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg) and o.value_as_number is distinct from 0)
      or (o.value_as_concept_id in (select concept_id from cs) and o.observation_concept_id not in (select concept_id from hx))))
select ed.person_id from ed
where not exists (select 1 from ev where ev.person_id = ed.person_id and ev.d >= ed.index_date)
