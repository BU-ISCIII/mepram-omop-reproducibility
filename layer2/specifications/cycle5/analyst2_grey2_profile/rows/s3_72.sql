with ed as (
  select distinct on (v.person_id) v.person_id, v.visit_occurrence_id, v.visit_start_date as index_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),
  (4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),
  (4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
car as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4280828)
select distinct c.person_id
from @cdm.observation c
join ed on ed.person_id = c.person_id
where c.observation_concept_id in (select concept_id from car)
  and coalesce(c.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(c.qualifier_concept_id, 0) not in (select concept_id from neg)
  and c.observation_date between ed.index_date - 365 and ed.index_date
