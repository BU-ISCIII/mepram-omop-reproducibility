/* s3_76 Nasogastric tube (item 70 Yes). R3 (H7, H2): Nasogastric tube in situ -> 4227418; value desc(4063122, 4227418) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4063122, 4227418))
