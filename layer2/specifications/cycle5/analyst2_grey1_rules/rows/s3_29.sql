with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4141062, 4260205, 37162916)
  union
  select 4178904
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.visit_occurrence_id is not null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and o.visit_occurrence_id is not null
union
select m.person_id from @cdm.measurement m
where m.measurement_concept_id in (select concept_id from cs)
  and m.visit_occurrence_id is not null
