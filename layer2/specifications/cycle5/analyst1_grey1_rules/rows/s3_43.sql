/* s3_43 Liver disease (item 25 = 1 or 2). R3 (H2, H3, H4); value desc(194984 Disease of liver, 4291005 Viral hepatitis) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (194984, 4291005))
