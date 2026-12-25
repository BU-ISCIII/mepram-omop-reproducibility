with devp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4145884, 4165384, 4298105, 4287375, 4003037, 40492327, 4214115, 4052413,
                                36715149, 4227418, 4120120, 4146536, 4324124, 4300185)
  union
  select 37204303
),
surg as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4301351
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37204304, 40481840, 1242869, 4155973, 4004517)
  except
  select concept_id from devp
)
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from surg)
  and o.observation_concept_id in (1340204, 1340218, 1340226, 1340222, 1340220)
