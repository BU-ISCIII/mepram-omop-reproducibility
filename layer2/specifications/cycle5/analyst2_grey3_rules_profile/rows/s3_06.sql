with vis as (
  select distinct on (v.person_id) v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
ed as (
  select p.person_id, coalesce(vis.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join vis on vis.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
rec as (
  select person_id, value_as_number as val, measurement_date as d
  from @cdm.measurement
  where measurement_concept_id in (3022304, 3007191, 3023631, 40766621) and value_as_number is not null
  union all
  select person_id, value_as_number, observation_date
  from @cdm.observation
  where observation_concept_id in (3022304, 3007191, 3023631, 40766621) and value_as_number is not null
),
best as (
  select distinct on (r.person_id) r.person_id, r.val
  from rec r join ed on ed.person_id = r.person_id
  order by r.person_id, abs(r.d - ed.index_date) nulls last, r.val desc
),
a as (
  select ed.person_id,
    coalesce(b.val::numeric,
      floor(date_part('year', age(ed.index_date::timestamp,
        coalesce(p.birth_datetime::date,
                 make_date(p.year_of_birth, coalesce(p.month_of_birth, 7),
                           coalesce(p.day_of_birth, case when p.month_of_birth is null then 1 else 15 end)))::timestamp
      )))::numeric) as age
  from ed
  join @cdm.person p on p.person_id = ed.person_id
  left join best b on b.person_id = ed.person_id
  where ed.index_date is not null
)
select person_id from a where age > 65
