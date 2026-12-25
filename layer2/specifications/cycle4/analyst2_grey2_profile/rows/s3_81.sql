with cs (concept_id) as (values (432250), (432545), (4328373))
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_status_concept_id = 32890
