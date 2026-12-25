with neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
h1m as (select unnest(array[1340216,1340217,1340221,1340223]) as concept_id),
dial as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4146536, 4120120, 4324124, 4032243))
select o.person_id from @cdm.observation o
join @cdm.concept c on c.concept_id = o.value_as_concept_id
where o.observation_concept_id in (select concept_id from h1m)
  and c.domain_id = 'Procedure'
  and o.value_as_concept_id not in (select concept_id from dial)
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
