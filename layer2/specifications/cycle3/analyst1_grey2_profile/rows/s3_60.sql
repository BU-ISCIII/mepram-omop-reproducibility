with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when e.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join ed_vc e on e.concept_id = vo.visit_concept_id
),
op as (
  select op1.person_id, min(op1.observation_period_start_date) as op_start
  from @cdm.observation_period op1
  group by op1.person_id
),
ix as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date,
         v.visit_occurrence_id
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
abx as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 21602795
)
select distinct de.person_id
from @cdm.drug_exposure de
join ix on ix.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from abx)
       or de.drug_source_concept_id in (select concept_id from abx))
  and (de.visit_occurrence_id is null
       or de.visit_occurrence_id <> coalesce(ix.visit_occurrence_id, -1))
  and de.drug_exposure_start_date <= ix.index_date + 365
