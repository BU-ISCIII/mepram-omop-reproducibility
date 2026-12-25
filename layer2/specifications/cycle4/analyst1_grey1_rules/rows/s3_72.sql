select distinct o.person_id
from @cdm.fact_relationship fr
join @cdm.observation o on o.observation_id = fr.fact_id_1
join @cdm.visit_occurrence v on v.person_id = o.person_id and v.visit_concept_id = 9203
where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
  and fr.relationship_concept_id in (44818768, 44818866)
  and o.observation_date between v.visit_start_date - 365 and v.visit_start_date
