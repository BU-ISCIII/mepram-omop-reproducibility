/* s3_47 Collagenopathy (item 17 Yes). R3 (H2, H3); value desc(255334 Collagen disease, 134442 Systemic sclerosis, 80809 Rheumatoid arthritis) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (255334, 134442, 80809))
