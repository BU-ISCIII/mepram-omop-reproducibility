/* s3_34 Diabetes (item 27 = 1 or 2). R3: OBSERVATION, attribute desc(1340204 History of event family), value desc(201820 Diabetes mellitus); H3 No rows (40481925) not read; H4 levels */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (201820))
