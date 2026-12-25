with carr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
  union select 4280828
),
pr as (
  select fr.fact_id_1 as carrier_id, fr.fact_id_2 as organism_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id in (44818768, 44818866)
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27
    and fr.domain_concept_id_2 = 27
    and fr.relationship_concept_id in (44818768, 44818866)
)
select distinct c.person_id
from @cdm.observation c
join pr on pr.carrier_id = c.observation_id
join @cdm.observation g
  on g.observation_id = pr.organism_id
 and g.person_id = c.person_id
where c.observation_concept_id in (select concept_id from carr)
  and g.obs_event_field_concept_id = 1147138
  and g.observation_concept_id <> 4259632
