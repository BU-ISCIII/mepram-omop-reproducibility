/* s3_71 ICU admission < last 12 months (item 62 Yes). R3 (H2, H3): value desc(4138933 Admission to intensive care unit); ICU visit branch removed (P2) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4138933))
