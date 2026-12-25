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
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340206
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from hat)
  and o.value_as_concept_id in (select concept_id from pr)
