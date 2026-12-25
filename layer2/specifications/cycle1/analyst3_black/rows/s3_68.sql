with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
h12 as (select unnest(array[1340204,1340216,1340217,1340218,1340220,1340221,1340222,1340223,1340226,4214956,4215685,40770405,3001062,3002660,4160039]) as concept_id),
ps as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 37204304 and ca.descendant_concept_id <> 37204304
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4145119, 4188466, 4214115, 4052413, 4322380, 36715149, 4227418)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h12)
  and o.value_as_concept_id in (select concept_id from ps)
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
union
select p.person_id from @cdm.procedure_occurrence p join idx i on i.person_id = p.person_id
where p.procedure_concept_id in (select concept_id from ps)
  and p.procedure_date >= i.index_date - 365 and p.procedure_date < i.index_date
