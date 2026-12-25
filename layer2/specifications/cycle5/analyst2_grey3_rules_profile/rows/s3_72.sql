with ed as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct o.person_id
from @cdm.observation o
join ed on ed.person_id = o.person_id
where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 4280828)
  and o.visit_occurrence_id is null
  and o.observation_date between ed.index_date - 365 and ed.index_date
