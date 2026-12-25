/* s3_29 Sign Fever = hyperthermia > 38 C (item 36 = 2). H5/H1: CONDITION_OCCURRENCE of the abnormal finding; item 36 = 0 is a normal finding outside this set. desc(37162916 Hyperthermia) + exact 4178904 Body temperature above reference range (exact: its descendant 437663 Fever is the symptom). Temperature fallback removed (H5) */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 37162916
                                  union select 4178904)
