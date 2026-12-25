with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37162916
  union select 4178904
  union select 4166729
  union select 4141062
)
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select c from cs)
  and co.visit_occurrence_id is not null and coalesce(co.condition_status_concept_id, 0) <> 32890
  and co.condition_source_value is not null
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select c from cs) and o.visit_occurrence_id is not null
  and o.observation_source_value is not null
