/* s3_35 Immunosuppression (item 29 Yes). R3 (H2, H3); value desc(4242843, 433740, 4157007, 4153516) minus desc(439727 HIV, 4267414 AIDS; item 24) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4242843, 433740, 4157007, 4153516)
                                except
                                select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (439727, 4267414))
