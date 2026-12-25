with car as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4280828
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4259632
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 37018321, 37018324)
),
lk as (
  select fr.fact_id_1::bigint as f1, fr.fact_id_2::bigint as f2
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
  union all
  select fr.fact_id_2::bigint, fr.fact_id_1::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
  union all
  select o.observation_event_id::bigint, o.observation_id::bigint
  from @cdm.observation o
  where o.obs_event_field_concept_id in (1147165, 1147762)
  union all
  select o.observation_id::bigint, o.observation_event_id::bigint
  from @cdm.observation o
  where o.obs_event_field_concept_id in (1147165, 1147762)
)
select distinct c.person_id
from @cdm.observation c
join lk on lk.f1 = c.observation_id
join @cdm.observation y on y.observation_id = lk.f2
where c.observation_concept_id in (select concept_id from car)
  and (y.observation_concept_id in (select concept_id from org) or y.observation_concept_id = 0)
