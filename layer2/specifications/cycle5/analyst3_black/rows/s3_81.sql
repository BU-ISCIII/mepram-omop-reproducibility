with idx as (
  select p.person_id,
         coalesce(ed.d, lv.d, op.d) as index_date
  from @cdm.person p
  left join (select vo.person_id, min(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              where vo.visit_concept_id in (9203, 262)
              group by vo.person_id) ed on ed.person_id = p.person_id
  left join (select vo.person_id, max(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              group by vo.person_id) lv on lv.person_id = p.person_id
  left join (select opx.person_id, min(opx.observation_period_start_date) as d
               from @cdm.observation_period opx
              group by opx.person_id) op on op.person_id = p.person_id
),
vis as (
  select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4327875, 44790687)
  union
  select concept_id from @cdm.concept where concept_id in (432250, 432545)
),
att as (
  select concept_id from @cdm.concept where concept_id in (4084383, 46234706, 762456)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
left join vis v on v.visit_occurrence_id = co.visit_occurrence_id
where co.condition_concept_id in (select concept_id from cs)
  and co.condition_start_date >= i.index_date
  and (v.visit_start_date is null or v.visit_start_date >= i.index_date)
  and coalesce(co.condition_status_concept_id, 0) <> 32906
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
left join vis v on v.visit_occurrence_id = o.visit_occurrence_id
where o.observation_concept_id in (select concept_id from cs)
  and o.observation_date >= i.index_date
  and (v.visit_start_date is null or v.visit_start_date >= i.index_date)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
left join vis v on v.visit_occurrence_id = o.visit_occurrence_id
where o.value_as_concept_id in (select concept_id from cs)
  and (o.observation_concept_id in (select concept_id from att) or o.observation_source_concept_id = 4084383)
  and o.observation_date >= i.index_date
  and (v.visit_start_date is null or v.visit_start_date >= i.index_date)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
left join vis v on v.visit_occurrence_id = o.visit_occurrence_id
where (o.observation_concept_id = 4084383 or o.observation_source_concept_id = 4084383)
  and o.value_as_concept_id in (4129922, 45877986)
  and o.observation_date >= i.index_date
  and (v.visit_start_date is null or v.visit_start_date >= i.index_date)
