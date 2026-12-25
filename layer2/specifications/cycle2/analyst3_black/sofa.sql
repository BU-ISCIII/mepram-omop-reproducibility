with idx as (
  select p.person_id, coalesce(e.d, a.d, op.d) as index_date
  from @cdm.person p
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d
             from @cdm.visit_occurrence v
             where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                          where ca.ancestor_concept_id in (9203, 262))
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) e on e.person_id = p.person_id
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d
             from @cdm.visit_occurrence v
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) a on a.person_id = p.person_id
  left join (select op1.person_id, min(op1.observation_period_start_date) as d
             from @cdm.observation_period op1 group by op1.person_id) op on op.person_id = p.person_id
),
v as (
  select m.person_id, m.value_as_number as value, m.measurement_date as d, m.measurement_id as rid,
         case when m.measurement_concept_id = 1616328 then 2 else 1 end as pri
  from @cdm.measurement m
  where (m.measurement_concept_id in (36684937, 1616852, 1616328)
         or m.measurement_source_concept_id in (36684937, 1616852, 1616328, 37156961, 37394662, 37394663))
    and m.value_as_number is not null
  union all
  select o.person_id, o.value_as_number, o.observation_date, o.observation_id,
         case when o.observation_concept_id = 1616328 then 4 else 3 end
  from @cdm.observation o
  where (o.observation_concept_id in (36684937, 1616852, 1616328)
         or o.observation_source_concept_id in (36684937, 1616852, 1616328, 37156961, 37394662, 37394663))
    and o.value_as_number is not null
)
select distinct on (v.person_id) v.person_id, v.value
from v
left join idx i on i.person_id = v.person_id
order by v.person_id, v.pri, abs(v.d - i.index_date) nulls last, v.rid
