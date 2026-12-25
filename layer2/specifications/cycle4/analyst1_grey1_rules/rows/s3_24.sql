with cs as (select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4120294, 37205044)),
src(c) as (values (4149860), (4118585), (40319943), (4012228), (40304491), (44813617))
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select c from cs)
  and co.visit_occurrence_id is not null and coalesce(co.condition_status_concept_id, 0) <> 32890
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select c from cs) and o.visit_occurrence_id is not null
union
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id = 0 and co.condition_source_concept_id in (select c from src)
  and co.visit_occurrence_id is not null
union
select o.person_id from @cdm.observation o
where o.observation_concept_id = 0 and o.observation_source_concept_id in (select c from src)
  and o.visit_occurrence_id is not null
