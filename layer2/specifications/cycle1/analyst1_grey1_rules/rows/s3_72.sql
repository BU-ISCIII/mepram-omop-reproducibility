-- s3_72 'MDRO colonisation' < last 12 months: any previous-colonisation record dated 0 to 365 days before the index date (rows.csv; item 86 not used, E11). Record = organism OBSERVATION (1147138) of a visit-NULL culture chain not linked from a previous-infection condition (as s3_69, any organism incl. 4259632); its date is the colonisation date (L2, M5)
with idx as (
  select v.person_id, min(v.visit_start_date) as index_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id = 9203
  group by v.person_id
)
select distinct o.person_id
from @cdm.observation o
join @cdm.measurement m on m.measurement_id = o.observation_event_id
join idx i on i.person_id = o.person_id
where o.obs_event_field_concept_id = 1147138
  and m.visit_occurrence_id is null
  and o.observation_date between i.index_date - 365 and i.index_date
  and not exists (select 1
                  from @cdm.fact_relationship fr
                  where fr.domain_concept_id_1 = 19
                    and fr.domain_concept_id_2 = 27
                    and fr.fact_id_2 = o.observation_id)
