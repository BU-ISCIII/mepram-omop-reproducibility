with car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
  union
  select 4280828
),
lnk as (
  select fr.fact_id_1 as car_id, fr.fact_id_2 as org_obs_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818768
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id = 44818866
)
select distinct c.person_id
from @cdm.observation c
join lnk l on l.car_id = c.observation_id
join @cdm.observation g on g.observation_id = l.org_obs_id
where c.observation_concept_id in (select concept_id from car)
  and c.visit_occurrence_id is null
  and g.person_id = c.person_id
  and coalesce(g.observation_concept_id, 0) <> 4259632
