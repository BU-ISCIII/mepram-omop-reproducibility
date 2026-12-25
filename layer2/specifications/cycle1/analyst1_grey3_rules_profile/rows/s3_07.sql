-- s3_07 Men: sex = Male (item 5 = 0), person.gender_concept_id 8507 MALE
select p.person_id
from @cdm.person p
where p.gender_concept_id = 8507
