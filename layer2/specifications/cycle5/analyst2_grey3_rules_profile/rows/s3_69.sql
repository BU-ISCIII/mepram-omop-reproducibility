with car as (
  select o.person_id, o.observation_id
  from @cdm.observation o
  where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id = 4280828)
    and o.visit_occurrence_id is null
),
fr_link as (
  select fr.fact_id_1 as carrier_id, fr.fact_id_2 as organism_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818768
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818866
)
select distinct c.person_id
from car c
join fr_link l on l.carrier_id = c.observation_id
join @cdm.observation g on g.observation_id = l.organism_id
where g.observation_concept_id <> 4259632
