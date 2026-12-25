/* s3_73 Prosthetic cardiac valve (item 72 Yes). R3 (H7, H2): Prosthetic heart valve in situ -> 4145884; biologic and metal valve in situ -> desc(4165384); plus spec_start set */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4102679, 4145884, 4165384)
                                union select unnest(array[42538119, 4145119]))
