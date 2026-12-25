/* s3_65 Ambulatory invasive procedures in the last month (item 65 Yes), revised: history OBSERVATION with an attribute in
   desc(1340204 History of event) (H2: 1340204 or a time-qualified concept of its family) and value in the unchanged set
   (exact 4322976 Procedure, desc 4155973 Outpatient procedure, desc 4004517 Ambulatory surgery). achilles 822:
   1340216 + 4004517 (502 records). Procedure, device and condition branches dropped: the only procedure is 3655896
   vasopressors (achilles 600s) and DEVICE_EXPOSURE is empty (N1). */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4155973, 4004517)
  union select 4322976
),
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from cs)
