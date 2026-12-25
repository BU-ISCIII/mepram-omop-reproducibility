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
s as (
  select m.person_id, m.value_as_number as value,
         case when m.measurement_concept_id in (1616852, 36684937) then 1
              when m.measurement_concept_id = 1616328 then 2
              else 3 end as pri,
         m.measurement_date as d, cast(m.measurement_id as bigint) as rid
  from @cdm.measurement m
  where (m.measurement_concept_id in (1616852, 36684937, 1616328)
         or m.measurement_source_concept_id in (37156961, 37394663))
    and m.value_as_number is not null
  union all
  select o.person_id, o.value_as_number,
         case when o.observation_concept_id in (1616852, 36684937) then 1
              when o.observation_concept_id = 1616328 then 2
              else 3 end,
         o.observation_date, cast(o.observation_id as bigint)
  from @cdm.observation o
  where (o.observation_concept_id in (1616852, 36684937, 1616328)
         or o.observation_source_concept_id in (37156961, 37394663))
    and o.value_as_number is not null
)
select z.person_id, z.value
from (
  select s.person_id, s.value,
         row_number() over (partition by s.person_id
                            order by s.pri, abs(s.d - ix.index_date), s.rid) as rn
  from s
  left join ix on ix.person_id = s.person_id
) z
where z.rn = 1
