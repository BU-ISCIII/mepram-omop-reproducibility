with car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
)
select distinct c.person_id
from @cdm.observation c
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27
 and fr.fact_id_1 = c.observation_id
 and fr.domain_concept_id_2 = 27
 and fr.relationship_concept_id = 44818768
join @cdm.observation g
  on g.observation_id = fr.fact_id_2
 and g.person_id = c.person_id
where c.observation_concept_id in (select concept_id from car)
  and c.visit_occurrence_id is null
  and g.observation_concept_id <> 4259632
