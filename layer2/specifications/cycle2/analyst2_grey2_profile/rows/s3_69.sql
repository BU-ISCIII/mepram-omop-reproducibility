with org as (
  select descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id = 4259632
)
select distinct c.person_id
from @cdm.observation c
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27
 and fr.fact_id_1 = c.observation_id
 and fr.domain_concept_id_2 = 27
join @cdm.observation o
  on o.observation_id = fr.fact_id_2
 and o.person_id = c.person_id
where c.observation_concept_id = 4280828
  and o.observation_concept_id in (select concept_id from org)
