-- White box: organisms attached (1147138) to a blood culture
with
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.measurement_concept_id in (select concept_id from @cdm.concept where vocabulary_id = 'LOINC'
    and concept_code in ('600-7', '601-5', '5883-4', '38401-6', '11475-1')) and m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225),
named as (
  select concept_id, case concept_code when '112283007' then 'Escherichia coli' when '56415008' then 'Klebsiella pneumoniae'
    when '3092008' then 'Staphylococcus aureus' when '52499004' then 'Pseudomonas aeruginosa'
    when '9861002' then 'Streptococcus pneumoniae' end as aetiology
  from @cdm.concept where vocabulary_id = 'SNOMED' and concept_code in ('112283007', '56415008', '3092008', '52499004', '9861002')),
enterobacterales as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  join @cdm.concept c on c.concept_id = ca.ancestor_concept_id and c.vocabulary_id = 'SNOMED' and c.concept_code = '417937002')
select o.observation_id as isolate_id, o.person_id, o.observation_concept_id as organism_concept_id,
       coalesce(n.aetiology, case when o.observation_concept_id in (select concept_id from enterobacterales) then 'Other Enterobacterales'
                                  else 'Other bacteria' end) as aetiology,
       case when exists (select 1 from @cdm.observation x where x.observation_concept_id = 37017134 and x.value_as_concept_id = 9191
                         and x.obs_event_field_concept_id = 1147165 and x.observation_event_id = o.observation_id) then 1 else 0 end as mdro
from @cdm.observation o
join bc on bc.measurement_id = o.observation_event_id
left join named n on n.concept_id = o.observation_concept_id
where o.obs_event_field_concept_id = 1147138
