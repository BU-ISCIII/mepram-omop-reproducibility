-- White box: Infection < last 12 months
select person_id from @cdm.condition_occurrence
where condition_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373) and condition_status_concept_id is null
  and condition_source_value is not null and trim(condition_source_value) not in ('', 'NaN', 'nan', 'NA')
