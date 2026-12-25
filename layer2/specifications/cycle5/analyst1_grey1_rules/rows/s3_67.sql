/* s3_67 Urinary catheter (item 69 Yes). R3 (H7, H2): Urinary catheter in situ -> 36715149; urethral, suprapubic, indwelling in situ values are in desc(36715149, 4257824); value set as spec_start */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4070667, 4035421, 4145603, 36715149, 4257824))
