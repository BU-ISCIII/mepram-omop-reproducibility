with pr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1242869
  union
  select unnest(array[40481840, 37204304])
  union
  select concept_id from @cdm.concept
  where domain_id = 'Procedure' and standard_concept = 'S'
    and lower(concept_name) like '%prosthe%' and lower(concept_name) not like '%valve%'
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4145119, 4165384)
),
sx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4301351
  except
  select concept_id from pr
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4004517, 4155973, 4300185, 4120445, 37154552, 4322471, 4287375, 4145119, 4165384,
                                4214115, 4052413, 36715149, 4227418, 4032243, 4120120, 4324124)
  except
  select unnest(array[37204303, 37204304, 40492327, 4322976])
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340206
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hat)
  and o.value_as_concept_id in (select concept_id from sx)
