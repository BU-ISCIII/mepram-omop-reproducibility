/* s3_32 Hypothermia < 36 C (item 36 = 1). H5/H1: CONDITION_OCCURRENCE of the abnormal finding. desc(435371 Hypothermia) + 3661548 Body temperature below reference range. Temperature fallback removed (H5) */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 435371
                                  union select 3661548)
