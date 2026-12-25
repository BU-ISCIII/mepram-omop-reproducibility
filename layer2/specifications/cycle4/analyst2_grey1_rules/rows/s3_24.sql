with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4120294, 37205044)
),
src (concept_id) as (
  values (4149860), (4012228), (40304491), (4118585), (40319943), (44813617)
)
select co.person_id from @cdm.condition_occurrence co
where (co.condition_concept_id in (select concept_id from cs)
       or co.condition_source_concept_id in (select concept_id from src))
  and co.visit_occurrence_id is not null
  and co.condition_status_concept_id is null
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or o.observation_source_concept_id in (select concept_id from src))
  and o.visit_occurrence_id is not null
