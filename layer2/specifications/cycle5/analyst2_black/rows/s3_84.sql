with vis as (select v.person_id, v.visit_start_date, row_number() over (partition by v.person_id order by case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (9203, 262)) then 0 else 1 end, v.visit_start_date, v.visit_occurrence_id) as rn from @cdm.visit_occurrence v),
ed as (select p.person_id, coalesce(v.visit_start_date, (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p left join vis v on v.person_id = p.person_id and v.rn = 1),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
hx as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (1340204, 40481925, 4030249, 4032324)),
cs as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (201093, 4320030, 435613, 4299470)
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (132797, 196236, 132736, 4291005)
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4181811, 42537216, 1077006, 72410, 4180167, 4178815, 43021259, 4193988, 4075295, 4021397, 4302765, 4062133, 199067, 4200518)
  except select x from (values (4258835), (43021283), (4193176)) v(x))
select co.person_id from @cdm.condition_occurrence co join ed on ed.person_id = co.person_id
where co.condition_concept_id in (select concept_id from cs) and co.condition_start_date >= ed.index_date
union
select o.person_id from @cdm.observation o join ed on ed.person_id = o.person_id
where o.observation_date >= ed.index_date and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs) and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg) and o.value_as_number is distinct from 0)
    or (o.value_as_concept_id in (select concept_id from cs) and o.observation_concept_id not in (select concept_id from hx)))
