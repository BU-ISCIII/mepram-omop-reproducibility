with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
abx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 21602795
)
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
  and de.drug_exposure_start_date <= i.index_date + 365
  and de.visit_occurrence_id is null
  and not exists (select 1 from @cdm.episode_event ee
                  where ee.event_id = de.drug_exposure_id
                    and ee.episode_event_field_concept_id in (1147094, 1147707))
