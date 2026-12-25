with
ix as (
  select p.person_id, v.visit_occurrence_id as ed_visit_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262)
                    or vo.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
                  then 0 else 1 end, vo.visit_start_date, vo.visit_occurrence_id
    limit 1) v on true
  left join (select person_id, min(observation_period_start_date) as op_start from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
rec as (
  select x.person_id, x.val,
         row_number() over (partition by x.person_id order by x.pref, abs(x.dt - ix.index_date) nulls last, x.dt desc, x.val desc) as rn
  from (
    select m.person_id, m.value_as_number as val, m.measurement_date as dt,
           case when 42538860 in (m.measurement_concept_id, m.measurement_source_concept_id) then 0 else 1 end as pref
    from @cdm.measurement m
    where (m.measurement_concept_id in (42538860, 715970) or m.measurement_source_concept_id in (42538860, 715970))
      and m.value_as_number is not null
    union all
    select o.person_id, o.value_as_number, o.observation_date,
           case when 42538860 in (o.observation_concept_id, o.observation_source_concept_id) then 0 else 1 end
    from @cdm.observation o
    where (o.observation_concept_id in (42538860, 715970) or o.observation_source_concept_id in (42538860, 715970))
      and o.value_as_number is not null
  ) x left join ix on ix.person_id = x.person_id
)
select person_id, val as value from rec where rn = 1
