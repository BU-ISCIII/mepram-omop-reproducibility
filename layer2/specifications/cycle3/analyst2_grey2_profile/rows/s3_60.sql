with idx as (
  select p.person_id, coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
atc as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 21602795
)
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where de.visit_occurrence_id is null
  and (de.drug_concept_id in (select concept_id from atc)
       or de.drug_source_concept_id in (select concept_id from atc))
  and de.drug_exposure_start_date <= i.index_date + 365
