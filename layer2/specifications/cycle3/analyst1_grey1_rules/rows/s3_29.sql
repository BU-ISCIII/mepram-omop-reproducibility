with ix as (
  select p.person_id,
         coalesce(v.index_date, op.op_start + 365) as index_date
  from @cdm.person p
  left join (
    select vo.person_id, min(vo.visit_start_date) as index_date
    from @cdm.visit_occurrence vo
    where vo.visit_concept_id = 9203
    group by vo.person_id
  ) v on v.person_id = p.person_id
  left join (
    select op1.person_id, min(op1.observation_period_start_date) as op_start
    from @cdm.observation_period op1
    group by op1.person_id
  ) op on op.person_id = p.person_id
),
hy as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4260205, 37162916)
  union select 4178904
  union select 4141062
),
prim as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from hy)
    and co.visit_occurrence_id is not null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
  union
  select m.person_id
  from @cdm.measurement m
  where m.measurement_concept_id = 4141062
    and m.visit_occurrence_id is not null
),
fb as (
  select co.person_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.condition_concept_id = 437663
    and co.condition_start_date = ix.index_date
    and co.visit_occurrence_id is not null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
)
select prim.person_id
from prim
union
select fb.person_id
from fb
where not exists (select 1 from prim)
