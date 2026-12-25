/* s3_69 Colonisation in the last 12 months (items 81-85), revised: a colonisation record (carrier OBSERVATION in
   desc(4280828 Carrier of infectious organism), L2) whose FACT_RELATIONSHIP 44818768 Has causative agent (domain 27 to 27)
   points to an organism OBSERVATION other than 4259632 Organism (M2: 4259632 marks a record without organism, item 85
   empty). No date restriction (rows.csv, E11). ext03: 4280828 to organism links, achilles 800: 4280828, 227 persons. */
select distinct c.person_id
from @cdm.observation c
join @cdm.fact_relationship fr
  on fr.domain_concept_id_1 = 27
 and fr.fact_id_1 = c.observation_id
 and fr.relationship_concept_id = 44818768
 and fr.domain_concept_id_2 = 27
join @cdm.observation g
  on g.observation_id = fr.fact_id_2
 and g.person_id = c.person_id
where c.observation_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                   where ca.ancestor_concept_id = 4280828)
  and g.observation_concept_id <> 4259632
