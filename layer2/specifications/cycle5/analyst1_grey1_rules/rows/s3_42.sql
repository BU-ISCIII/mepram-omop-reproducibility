/* s3_42 Dementia (item 14 Yes). R3 (H2, H3); value desc(4182210) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4182210))
