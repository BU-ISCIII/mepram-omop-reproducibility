/* s3_32 Hypothermia below 36 C (item 36 = 1), revised: CONDITION_OCCURRENCE in desc(435371 Hypothermia) or 3661548 Body
   temperature below reference range. H1, H5: temperature fallback dropped as in s3_29 (achilles 400: 435371, 248 persons). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id = 3661548
   or co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 435371)
