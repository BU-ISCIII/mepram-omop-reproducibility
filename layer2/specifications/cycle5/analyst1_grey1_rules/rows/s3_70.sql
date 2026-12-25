/* s3_70 Non-prosthetic surgery < last 12 months (item 63 Yes). R3 (H2, H3): value exactly 4301351 Surgical procedure (its descendants are other items' procedures) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id = 4301351
