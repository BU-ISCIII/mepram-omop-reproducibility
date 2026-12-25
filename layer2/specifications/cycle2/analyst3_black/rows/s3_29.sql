with cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37162916)
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (4178904, 4141062)
),
vs as (
  select cs.concept_id from cs
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (45879562)
),
hx as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (4214956, 40481925, 4032324)
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 4124462, 45878582, 4272339,
                         45880729, 45878588, 4253629, 4032324, 4139623, 42530718, 4142856, 36307742, 763692, 4129922)
     or (c.domain_id in ('Meas Value', 'Observation') and c.concept_class_id in ('Answer', 'Qualifier Value')
         and lower(c.concept_name) in ('no', 'negative', 'absent', 'not detected', 'none', 'false', 'not present',
                                       'no growth', 'not isolated', 'unknown', 'never', 'known absent'))
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')
union
select m.person_id from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cs)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(m.value_as_number, 1) <> 0
union
select o.person_id from @cdm.observation o
where o.value_as_concept_id in (select concept_id from vs)
  and o.observation_concept_id not in (select concept_id from hx)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id from @cdm.measurement m
where m.value_as_concept_id in (select concept_id from vs)
