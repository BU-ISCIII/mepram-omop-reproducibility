/* s3_63 Venous catheter (item 68 Yes). R3 (H7, H2): History-of attribute with the insertion procedure as value (CVC in situ -> 4052413; IV, PICC, tunnelled in situ -> desc(4214115)); value set as spec_start */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4214115, 4052413, 4124377, 4179206, 4161814)
                                union select 4121349)
