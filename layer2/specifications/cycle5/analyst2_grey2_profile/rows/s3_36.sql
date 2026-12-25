with neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),
  (4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),
  (4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
hist as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204),
nohist as (select descendant_concept_id as concept_id from @cdm.concept_ancestor
           where ancestor_concept_id in (4189457, 4030249, 4032324))
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (443392, 432851)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
except
select n.person_id
from @cdm.observation n
where n.observation_concept_id in (select concept_id from nohist)
  and n.value_as_concept_id = 443392
