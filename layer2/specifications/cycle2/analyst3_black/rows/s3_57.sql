with idx as (
  select p.person_id, coalesce(e.d, a.d, op.d) as index_date, coalesce(e.vid, a.vid) as index_visit_id
  from @cdm.person p
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                          where ca.ancestor_concept_id in (9203, 262))
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) e on e.person_id = p.person_id
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) a on a.person_id = p.person_id
  left join (select op1.person_id, min(op1.observation_period_start_date) as d
             from @cdm.observation_period op1 group by op1.person_id) op on op.person_id = p.person_id
),
q as (
  select m.person_id, m.value_as_number as val, m.measurement_date as d, 1 as pri, m.measurement_id as rid
  from @cdm.measurement m
  where (m.measurement_concept_id in (506600, 1616732) or m.measurement_source_concept_id in (506600, 506601, 1616732))
    and m.value_as_number is not null
  union all
  select o.person_id, o.value_as_number, o.observation_date, 2, o.observation_id
  from @cdm.observation o
  where (o.observation_concept_id in (506600, 1616732) or o.observation_source_concept_id in (506600, 506601, 1616732))
    and o.value_as_number is not null
),
pick as (
  select distinct on (q.person_id) q.person_id, q.val
  from q left join idx on idx.person_id = q.person_id
  order by q.person_id, q.pri, abs(q.d - idx.index_date) nulls last, q.rid
)
select pick.person_id from pick where pick.val = 3
