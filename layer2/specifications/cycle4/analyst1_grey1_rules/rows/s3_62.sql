with
m1 as (select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340216),
adm as (
  select o.person_id, o.observation_id, o.observation_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204)
    and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 8715)
)
select a.person_id from adm a where a.observation_concept_id in (select c from m1)
union
select a.person_id from adm a group by a.person_id having count(distinct a.observation_id) >= 2
