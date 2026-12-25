/* s3_62 Hospital admission in the last month (item 61 Yes), revised: OBSERVATION with observation_concept_id exactly
   1340216 History of event within 1 month and value in the admission set of s3_59. H2, P6, P7: rows are dated on the
   index date and the window is in the attribute (achilles 822: 1340216 + 8715, 869 records), so the date and count rule
   of spec_start (amendment 1) is withdrawn. */
with
adm as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (8715, 4205408, 4150408)
  union select unnest(array[3019044, 1002132])
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4176269, 4224134, 4197818, 4123930, 4138933)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340216
  and o.value_as_concept_id in (select concept_id from adm)
