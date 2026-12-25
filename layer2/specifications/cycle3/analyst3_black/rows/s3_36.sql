with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (443392, 438112)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4147164, 4189640, 432571, 317510, 437233)
),
cm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (36769180, 36768587)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
)
select c.person_id from @cdm.condition_occurrence c
where c.condition_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none')
union
select o.person_id from @cdm.observation o
where o.observation_concept_id between 1340204 and 1340226
  and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cm)
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
  and not (coalesce(m.value_as_concept_id, 0) = 0 and coalesce(m.value_as_number, 1) = 0)
