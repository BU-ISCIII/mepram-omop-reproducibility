with vis as (select v.person_id, v.visit_start_date, row_number() over (partition by v.person_id order by case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (9203, 262)) then 0 else 1 end, v.visit_start_date, v.visit_occurrence_id) as rn from @cdm.visit_occurrence v),
ed as (select p.person_id, coalesce(v.visit_start_date, (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p left join vis v on v.person_id = p.person_id and v.rn = 1),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
h as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204),
pi as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (81902, 4028389, 255848, 4175297, 4170143, 4028062, 196152, 3655135, 195856, 192956, 4098128, 4028265, 4119460, 201093, 4320030, 435613, 4299470, 4028070, 435785, 4181811, 42537216, 1077006, 4258835, 43021283, 4044878, 4181583, 4283893, 4226263, 4234533, 72410, 4180167, 4193176, 4193182, 4193988, 4075295, 4021397, 4302765, 4062133, 199067, 4200518, 4331670, 4328373)
  union select 432250
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4291005)
select co.person_id from @cdm.condition_occurrence co join ed on ed.person_id = co.person_id
where co.condition_concept_id in (select concept_id from pi)
  and (co.condition_start_date < ed.index_date or co.condition_status_concept_id = 32906)
union
select o.person_id from @cdm.observation o join ed on ed.person_id = o.person_id
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from h) and o.value_as_concept_id in (select concept_id from pi))
    or (o.observation_concept_id in (select concept_id from pi) and o.observation_date < ed.index_date
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg) and o.value_as_number is distinct from 0))
