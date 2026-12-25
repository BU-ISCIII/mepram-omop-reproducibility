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
ix as (
  select p.person_id, v.visit_start_date as index_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
),
ch as (
  select m.person_id, m.value_as_number as value,
         case when m.measurement_concept_id = 42538860 then 1 else 2 end as pri,
         m.measurement_date as d, cast(m.measurement_id as bigint) as rid
  from @cdm.measurement m
  where m.measurement_concept_id in (42538860, 715970)
    and m.value_as_number is not null
  union all
  select o.person_id, o.value_as_number,
         case when o.observation_concept_id = 42538860 then 1 else 2 end,
         o.observation_date, cast(o.observation_id as bigint)
  from @cdm.observation o
  where o.observation_concept_id in (42538860, 715970)
    and o.value_as_number is not null
)
select z.person_id, z.value
from (
  select ch.person_id, ch.value,
         row_number() over (partition by ch.person_id
                            order by ch.pri, abs(ch.d - ix.index_date), ch.rid) as rn
  from ch
  left join ix on ix.person_id = ch.person_id
) z
where z.rn = 1
