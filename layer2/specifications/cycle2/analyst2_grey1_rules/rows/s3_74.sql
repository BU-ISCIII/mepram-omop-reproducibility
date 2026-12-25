with hd as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4120120, 40480136, 46273700)
  union
  select unnest(array[4019967, 4146536, 4032243])
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select concept_id from hd)
