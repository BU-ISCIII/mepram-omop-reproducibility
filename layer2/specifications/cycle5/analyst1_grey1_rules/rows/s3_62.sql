/* s3_62 Hospital admission < last month (item 61 Yes). R3 (H2, H3, P7): admission concept as value with attribute in desc(1340216 History of event within 1 month). Value set as s3_59 */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340216)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (8715, 4205408, 4150408)
                                union select unnest(array[3019044, 1002132])
                                except
                                select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4176269, 4224134, 4197818, 4123930, 4138933))
