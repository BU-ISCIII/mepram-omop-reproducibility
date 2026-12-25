/* s3_65 Ambulatory invasive procedures < last month (item 65 Yes). R3 (H2, H3): value exact 4322976 Procedure (Maps to of Invasive procedure, V1) + desc(4155973 Outpatient procedure, 4004517 Ambulatory surgery) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4155973, 4004517)
                                union select 4322976)
