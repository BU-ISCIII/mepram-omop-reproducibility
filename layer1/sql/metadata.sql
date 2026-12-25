-- Provenance of the instance: CDM and vocabulary versions and row counts.
select 'cdm_source' as item, cdm_source_name || ' | CDM ' || cdm_version || ' | vocabulary ' || vocabulary_version as value
from @cdm.cdm_source
union all select 'vocabulary ' || vocabulary_id, vocabulary_version from @cdm.vocabulary
  where vocabulary_id in ('SNOMED', 'LOINC', 'RxNorm', 'None')
union all select 'rows person', count(*)::text from @cdm.person
union all select 'rows visit_occurrence', count(*)::text from @cdm.visit_occurrence
union all select 'rows condition_occurrence', count(*)::text from @cdm.condition_occurrence
union all select 'rows observation', count(*)::text from @cdm.observation
union all select 'rows measurement', count(*)::text from @cdm.measurement
union all select 'rows drug_exposure', count(*)::text from @cdm.drug_exposure
union all select 'rows fact_relationship', count(*)::text from @cdm.fact_relationship;
