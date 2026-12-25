/* s3_77 Ventriculoperitoneal shunt (item 71 Yes). R3 (H2, H3; not an H7 device): value desc(4107114, 4122288, 4188466 VP shunt, 4003037 Creation of CSF shunt) + exact 40492327 */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4107114, 4122288, 4188466, 4003037)
                                union select 40492327)
