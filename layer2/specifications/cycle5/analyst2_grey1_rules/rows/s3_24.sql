with cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4120294, 37205044)
)
select co.person_id from @cdm.condition_occurrence co
where (co.condition_concept_id in (select concept_id from cs)
       or (co.condition_concept_id = 0 and co.condition_source_concept_id = 4149860))
  and co.visit_occurrence_id is not null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs)
       or (o.observation_concept_id = 0 and o.observation_source_concept_id = 4149860))
  and o.visit_occurrence_id is not null
