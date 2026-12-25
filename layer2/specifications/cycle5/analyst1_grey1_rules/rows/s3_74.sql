/* s3_74 Permanent haemodialysis (item 66 Yes). R3 (H2, H3): value desc(4120120 Hemodialysis, 40480136 Dependence on hemodialysis) + exact 4019967 (its child is peritoneal dependence) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4120120, 40480136)
                                union select 4019967)
