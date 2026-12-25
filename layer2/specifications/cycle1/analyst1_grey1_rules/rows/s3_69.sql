-- s3_69 Colonisation < last 12 months (form 'Previous colonisation', item 85 filled): organism OBSERVATION (obs_event_field_concept_id 1147138, M2) of a culture MEASUREMENT with visit NULL (M5, P5) that is not the target of a previous-infection FACT_RELATIONSHIP (domain 19 -> 27, L1), i.e. a colonisation chain (L2); organism filled = concept other than the placeholder 4259632 (M2); no date restriction (rows.csv)
select distinct o.person_id
from @cdm.observation o
join @cdm.measurement m on m.measurement_id = o.observation_event_id
where o.obs_event_field_concept_id = 1147138
  and m.visit_occurrence_id is null
  and o.observation_concept_id <> 4259632
  and not exists (select 1
                  from @cdm.fact_relationship fr
                  where fr.domain_concept_id_1 = 19
                    and fr.domain_concept_id_2 = 27
                    and fr.fact_id_2 = o.observation_id)
