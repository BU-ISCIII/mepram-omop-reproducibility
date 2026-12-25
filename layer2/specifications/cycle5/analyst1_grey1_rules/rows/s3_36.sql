/* s3_36 Solid neoplasm (item 20 = 2 or 3). R3 (H2). H3 exception: item 20 is malignant neoplasm in general; H4: every level has a row in desc(443392). Value desc(443392, 432851) minus haematological (items 22, 23 and their item-21 codes) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (443392, 432851)
                                except
                                select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4147164, 4212328, 4079147, 437233, 432571, 317510))
