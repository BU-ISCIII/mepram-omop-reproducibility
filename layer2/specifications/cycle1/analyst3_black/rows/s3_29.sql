with neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
fs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37162916, 4260205)
  union
  select 4178904
),
dirv as (select unnest(array[4328749,45876384,4084765,4124458,1620380,437663]) as concept_id),
vs as (select unnest(array[3020891,4302666,3006322,3025085,3022060,3025163,3025926,4174894,21490590,3007416,3025704]) as concept_id),
flag as (
  select co.person_id from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from fs)
  union
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from fs)
    and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
    and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
    and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
  union
  select m.person_id from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from fs)
    and (m.value_as_concept_id is null or m.value_as_concept_id not in (select concept_id from neg))
    and not (m.value_as_concept_id is null and coalesce(m.value_as_number, -1) = 0)
    and lower(trim(coalesce(m.value_source_value, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
  union
  select m.person_id from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from vs)
    and (m.value_as_concept_id in (select concept_id from fs) or m.value_as_concept_id in (select concept_id from dirv))
),
anyflag as (
  select co.person_id from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from fs)
  union all
  select o.person_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from fs) or o.value_as_concept_id in (select concept_id from fs)
  union all
  select m.person_id from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from fs) or m.value_as_concept_id in (select concept_id from fs)
     or (m.measurement_concept_id in (select concept_id from vs) and m.value_as_concept_id in (select concept_id from dirv))
),
tv as (
  select m.person_id,
         case when m.unit_concept_id = 9289 then (m.value_as_number - 32) * 5.0 / 9 else m.value_as_number end as t
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from vs) and m.value_as_number is not null
)
select person_id from flag
union
select tv.person_id from tv
where tv.t > 38 and tv.t < 46
  and not exists (select 1 from anyflag)
