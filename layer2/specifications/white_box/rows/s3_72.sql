-- White box: MDRO colonisation < last 12 months
with idx as (select v.person_id, v.visit_start_date as index_date from @cdm.visit_occurrence v)
select o.person_id
from @cdm.observation o
join idx on idx.person_id = o.person_id
where o.observation_concept_id = 4280828
  and o.observation_date between idx.index_date - 365 and idx.index_date
  and exists (select 1 from @cdm.fact_relationship fr where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 27
              and fr.relationship_concept_id = 44818768 and fr.fact_id_1 = o.observation_id)
