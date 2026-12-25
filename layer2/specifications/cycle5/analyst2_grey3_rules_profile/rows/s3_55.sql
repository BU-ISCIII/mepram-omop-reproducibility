with vis as (
  select distinct on (v.person_id) v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
v as (
  select person_id, value_as_number as val, measurement_date as d
  from @cdm.measurement
  where measurement_concept_id in (506600, 1616732) and value_as_number is not null
  union all
  select person_id, value_as_number, observation_date
  from @cdm.observation
  where observation_concept_id in (506600, 1616732) and value_as_number is not null
),
q as (
  select distinct on (v.person_id) v.person_id, v.val
  from v left join vis on vis.person_id = v.person_id
  order by v.person_id, abs(v.d - vis.visit_start_date) nulls last, v.val desc
)
select q.person_id from q where q.val = 1
