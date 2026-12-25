/* s3_70 Non-prosthetic surgery in the last 12 months (item 63 Yes), revised: history OBSERVATION with an attribute in
   desc(1340204) (H2) and value exactly 4301351 Surgical procedure (its descendants include 4004517, 37204304-type
   procedures and 4145884 of other items). achilles 822: 1340218 + 4301351 (196 records). Other branches dropped (N1,
   procedure table holds only vasopressors). */
with
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id = 4301351
