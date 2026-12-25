with ed as (
  select person_id, min(visit_start_date) as index_date
  from @cdm.visit_occurrence
  where visit_concept_id = 9203
  group by person_id
),
car as (
  select fr.fact_id_1 as observation_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818768
  union
  select o.observation_id
  from @cdm.observation o
  where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id = 4280828)
)
select distinct o.person_id
from @cdm.observation o
join car on car.observation_id = o.observation_id
join ed on ed.person_id = o.person_id
where o.visit_occurrence_id is null
  and o.observation_date between ed.index_date - 365 and ed.index_date
