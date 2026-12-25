/* s3_06 Over 65 (item 8 Yes), revised: OBSERVATION 4010349 Age more than 65 years. P1: item 8 Yes is this row (ED visit,
   index date, no value), No gives no row, and the row exists exactly for persons aged 66 or more, so the age fallback of
   spec_start is not needed. Profile: achilles 800/822, 4010349, 2457 persons, no value. */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 4010349
