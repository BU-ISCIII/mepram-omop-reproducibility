with cs(concept_id) as (values (436222), (4162499))
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.visit_occurrence_id is not null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cs)
  and o.visit_occurrence_id is not null
