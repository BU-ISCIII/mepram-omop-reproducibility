-- s3_69 Colonisation < last 12 months (form 'Previous colonisation', item 85 filled): organism observation (4259632 Organism + desc, MDRO concepts excluded) linked by FACT_RELATIONSHIP, either direction, to a 4280828 Carrier of infectious organism observation of the same person, whatever the carrier answer; no date restriction (G6, G8 revised; E3, E8, E11)
with org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 45770553, 37018321)
),
car as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4280828
),
fr as (
  select f.fact_id_1::bigint as id1, f.fact_id_2::bigint as id2
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
  union
  select f.fact_id_2::bigint, f.fact_id_1::bigint
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 27
)
select distinct oo.person_id
from @cdm.observation oo
join fr on fr.id1 = oo.observation_id
join @cdm.observation co on co.observation_id = fr.id2
where oo.observation_concept_id in (select concept_id from org)
  and co.observation_concept_id in (select concept_id from car)
  and co.person_id = oo.person_id
