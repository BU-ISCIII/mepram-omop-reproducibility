with neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),
  (4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),
  (4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select x from (values (45770553), (37017134)) v(x)
),
car as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828),
fr as (
  select f.fact_id_1::bigint as id1, f.fact_id_2::bigint as id2
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id in (44818768, 44818866)
)
select distinct c.person_id
from @cdm.observation c
join fr on fr.id1 = c.observation_id
join @cdm.observation o on o.observation_id = fr.id2 and o.person_id = c.person_id
where c.observation_concept_id in (select concept_id from car)
  and (o.observation_concept_id in (select concept_id from org) or o.observation_concept_id = 0)
  and coalesce(c.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(c.qualifier_concept_id, 0) not in (select concept_id from neg)
