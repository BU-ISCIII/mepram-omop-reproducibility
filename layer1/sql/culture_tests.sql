-- Tests that a blood culture can carry. The ETL gives each culture the LOINC test that
-- names its specimen and the kingdom of the organism found: in blood, 600-7 Bacteria,
-- 601-5 Fungus and 5883-4 Virus identified in Blood by Culture; 38401-6 Protozoa
-- identified in Specimen for a protozoon; 11475-1 Microorganism identified in Specimen
-- by Culture for a record without organism. A negative culture carries the bacteria
-- test of its specimen.
select concept_id, concept_code
from @cdm.concept
where vocabulary_id = 'LOINC'
  and concept_code in ('600-7', '601-5', '5883-4', '38401-6', '11475-1');
