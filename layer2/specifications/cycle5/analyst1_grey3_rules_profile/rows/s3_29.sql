/* s3_29 Sign Fever = hyperthermia above 38 C (item 36 = 2), revised: CONDITION_OCCURRENCE 4178904 Body temperature above
   reference range (exact, its descendant 437663 Fever is the symptom) or desc(37162916 Hyperthermia). H1, H5: item 36 is
   always a condition row (abnormal finding, or 4337838 Temperature normal), derived by the ETL from item 35 when empty,
   so the temperature fallback of spec_start is dropped (achilles 400: 1168 + 248 + 2439 = 3855). */
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id = 4178904
   or co.condition_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 37162916)
