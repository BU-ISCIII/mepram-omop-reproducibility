with neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
hany as (
  select generate_series(1340204, 1340226) as concept_id
  union
  select unnest(array[4214956,4215685,40770405,3001062,3002660,4160039])
),
dev as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4102679, 4106992, 4121533, 1448781)),
prc as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4145884, 4145119)),
sts as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (42538119))
select x.person_id from @cdm.device_exposure x
where x.device_concept_id in (select concept_id from dev)
union
select p.person_id from @cdm.procedure_occurrence p
where p.procedure_concept_id in (select concept_id from prc)
union
select c.person_id from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from sts)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from hany)
  and (o.value_as_concept_id in (select concept_id from prc) or o.value_as_concept_id in (select concept_id from dev) or o.value_as_concept_id in (select concept_id from sts))
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from sts) or o.observation_concept_id in (select concept_id from dev) or o.observation_concept_id in (select concept_id from prc))
  and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
  and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
