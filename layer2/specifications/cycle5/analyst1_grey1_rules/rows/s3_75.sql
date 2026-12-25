/* s3_75 Peritoneal dialysis (item 67 Yes). R3 (H2, H3): value desc(4324124 Peritoneal dialysis, 40482357 Dependence on peritoneal dialysis) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4324124, 40482357))
