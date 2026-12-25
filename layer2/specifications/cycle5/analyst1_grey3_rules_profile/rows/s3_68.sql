/* s3_68 Prosthetic surgery in the last 12 months (item 64 Yes), revised: history OBSERVATION with an attribute in
   desc(1340204) (H2) and value exactly 37204304 Implantation procedure. achilles 822: 1340218 + 37204304 (278 records,
   No 4166732 + 37204304: 3577). Exact value because desc(37204304) contains 4208341 and 4120445 (item 30) and 4145884
   (item 72). Other branches dropped (procedure table holds only vasopressors, N1). */
with
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id = 37204304
