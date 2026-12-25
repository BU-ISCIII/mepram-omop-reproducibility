with cs as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4175297, 4028389, 255848)
  union select 4170143
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890 and co.condition_concept_id in (select c from cs)
