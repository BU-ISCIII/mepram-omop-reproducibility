with car as (
  select o.observation_id, o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id = 4280828)
    and o.visit_occurrence_id is null
),
corg as (
  select c.person_id, fr.fact_id_2 as org_id
  from car c
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 27 and fr.fact_id_1 = c.observation_id
   and fr.domain_concept_id_2 = 27 and fr.relationship_concept_id = 44818768
  union
  select c.person_id, fr.fact_id_1
  from car c
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_2 = 27 and fr.fact_id_2 = c.observation_id
   and fr.domain_concept_id_1 = 27 and fr.relationship_concept_id = 44818866
)
select distinct g.person_id
from corg g
join @cdm.observation y on y.observation_id = g.org_id
                       and y.person_id = g.person_id
where y.observation_concept_id <> 4259632
