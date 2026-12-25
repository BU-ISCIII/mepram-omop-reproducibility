/* s3_59 Hospital admission in the last 12 months (item 60 Yes), revised: OBSERVATION with observation_concept_id exactly
   1340218 History of event within 1 year and value in the admission set of spec_start (desc 8715 Hospital admission,
   4205408, 4150408, plus 3019044, 1002132, minus ED, outpatient, day-hospital and desc 4138933 ICU admission).
   H2, P7, achilles 822: item 60 = 1340218 + 8715 (1926 records), item 61 = 1340216 + 8715 (869), so the attribute tells
   the two items apart. Visit branch dropped (P2: the only visit is the ED visit). */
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
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (select concept_id from adm)
