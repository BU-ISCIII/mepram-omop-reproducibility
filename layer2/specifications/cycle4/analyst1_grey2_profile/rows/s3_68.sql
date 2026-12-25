with
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470))
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id = 37204304
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
