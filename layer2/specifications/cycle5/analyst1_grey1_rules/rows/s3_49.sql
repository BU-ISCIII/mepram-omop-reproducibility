/* s3_49 AIDS (item 24 Yes). R3 (H2, H3); value desc(4267414 AIDS, 439727 HIV infection) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4267414, 439727))
