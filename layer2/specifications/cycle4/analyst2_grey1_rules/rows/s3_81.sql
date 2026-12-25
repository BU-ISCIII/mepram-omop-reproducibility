with cs (concept_id) as (
  values (4327875), (432250), (432545), (4328373), (132797), (132736)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
  and not exists (select 1 from @cdm.condition_occurrence c2
                  where c2.person_id = co.person_id
                    and c2.condition_status_concept_id = 32890
                    and c2.condition_concept_id not in (select concept_id from cs))
