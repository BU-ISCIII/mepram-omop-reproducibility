with adm as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (8715, 4205408)
  union select 9201
  union select 262
),
pos as (
  select o.person_id, o.observation_id, o.observation_concept_id
  from @cdm.observation o
  where o.observation_concept_id between 1340204 and 1340226
    and o.value_as_concept_id in (select concept_id from adm)
),
neg as (
  select n.person_id from @cdm.observation n
  where n.observation_concept_id = 4166732
    and n.value_as_concept_id in (select concept_id from adm)
)
select p.person_id from pos p
where p.observation_concept_id in (1340216, 1340217, 1340221, 1340223)
union
select p.person_id from pos p
group by p.person_id
having count(distinct p.observation_id) >= 2
union
select p.person_id from pos p
where p.person_id in (select person_id from neg)
