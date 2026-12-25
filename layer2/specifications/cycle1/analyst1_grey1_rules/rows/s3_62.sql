-- s3_62 Hospital admission < last month (item 61 Yes): history row (P7, H2) whose history concept has a window of 1 month or less (desc 1340216 History of event within 1 month) with value in desc 8715 or desc 4205408; the window, not a date, separates item 61 from item 60 (H3; P7: rows dated on the index date); no No-row exclusion (the No rows of items 60 and 61 are identical)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (8715, 4205408)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
