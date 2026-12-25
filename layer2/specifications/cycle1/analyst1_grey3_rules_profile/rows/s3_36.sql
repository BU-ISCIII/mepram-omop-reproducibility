-- s3_36 Neoplasia, solid (item 20 = 2 or 3), revised: history OBSERVATION (1340204 History of event + desc, H2) whose value is exactly 443392 Malignant neoplastic disease (item 20 concept, negated by its No row, H3) or 432851 Metastatic malignant neoplasm (level 3, H4). Item 21 cancer-type values are not counted (H3 exception, E11)
with hist as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 1340204
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (443392, 432851)
