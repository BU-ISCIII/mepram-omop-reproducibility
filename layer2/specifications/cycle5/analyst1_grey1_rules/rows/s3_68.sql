/* s3_68 Prosthetic surgery < last 12 months (item 64 Yes). R3 (H2): value desc(40481840 Arthroplasty, 1242869, 4033677 Prosthetic implant) minus valve and shunt devices (items 72, 71), plus exact 37204304 Implantation procedure (Maps to of 4041259; no longer s3_64, H7) */
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 1340204)
  and o.value_as_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (40481840, 1242869, 4033677)
                                except
                                select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                where ca.ancestor_concept_id in (4102679, 4107114, 4122288)
                                union select 37204304)
