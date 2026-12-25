with cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4155973, 4004517)
  union
  select c.concept_id from @cdm.concept c where c.concept_id in (4322976)
),
src as (
  select c.concept_id from @cdm.concept c where c.concept_id in (40573496)
),
hist as (
  select c.concept_id from @cdm.concept c where c.concept_id in (1340204, 4214956, 1340216, 1340217, 1340221, 1340223)
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 4124462, 45878582, 4272339,
                         45880729, 45878588, 4253629, 4032324, 4139623, 42530718, 4142856, 36307742, 763692, 4129922)
     or (c.domain_id in ('Meas Value', 'Observation') and c.concept_class_id in ('Answer', 'Qualifier Value')
         and lower(c.concept_name) in ('no', 'negative', 'absent', 'not detected', 'none', 'false', 'not present',
                                       'no growth', 'not isolated', 'unknown', 'never', 'known absent'))
)
select pr.person_id from @cdm.procedure_occurrence pr
where pr.procedure_concept_id in (select concept_id from cs)
   or pr.procedure_source_concept_id in (select concept_id from src)
union
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
   or co.condition_source_concept_id in (select concept_id from src)
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or o.observation_source_concept_id in (select concept_id from src))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and (o.value_as_concept_id in (select concept_id from cs) or o.value_as_concept_id in (select concept_id from src))
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
