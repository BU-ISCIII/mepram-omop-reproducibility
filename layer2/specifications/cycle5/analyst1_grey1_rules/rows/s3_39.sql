/* s3_39 Chronic lung disease (item 15 Yes). R3 (H2, H3); value desc(4186898, 255573) + exact 4063381 */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4186898, 255573)
                                union select 4063381)
