with neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
attr as (
  select unnest(array[3019237,37158808,37158809,46234707,46234710,3013360,3025141,4206460,46234711]) as concept_id
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (200219)
    and ca.descendant_concept_id not in (select x.descendant_concept_id from @cdm.concept_ancestor x
                                         where x.ancestor_concept_id in (4012551, 4167250, 4152353, 4090433, 4010657))
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
  and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from attr)
  and o.value_as_concept_id in (select concept_id from cs)
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
