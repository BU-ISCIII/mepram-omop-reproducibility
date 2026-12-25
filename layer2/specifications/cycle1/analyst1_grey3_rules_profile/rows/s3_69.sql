-- s3_69 Colonisation < last 12 months (form Previous colonisation, item 85 filled), revised: carrier OBSERVATION 4280828 + desc without visit (L2), linked by FACT_RELATIONSHIP 44818768 or 44818866 to an organism OBSERVATION of its culture (obs_event_field_concept_id 1147138, M2) whose concept is not 4259632 Organism (organism not filled, M2), no date restriction
with car as (
  select o.observation_id, o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (
          select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828)
    and o.visit_occurrence_id is null
),
lnk as (
  select fr.fact_id_1 as carrier_id, fr.fact_id_2 as organism_id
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
from car c
join lnk l on l.carrier_id = c.observation_id
join @cdm.observation g on g.observation_id = l.organism_id
where g.obs_event_field_concept_id = 1147138
  and g.observation_concept_id <> 4259632
