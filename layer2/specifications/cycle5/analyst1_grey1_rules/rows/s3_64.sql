/* s3_64 Other indwelling devices (item 73 Yes). H7: History-of attribute with value = Maps to value of 4265443 Device in situ, exactly 37204303 Insertion procedure (its descendants are the other devices) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id = 37204303
