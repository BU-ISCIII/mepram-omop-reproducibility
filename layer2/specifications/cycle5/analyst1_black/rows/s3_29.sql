/* s3_29 Sign Fever = hyperthermia > 38 C (item 36 = 2): desc(37162916 Hyperthermia) + 4178904 Body temperature above reference range (exact; its descendant 437663 Fever is the symptom). Fallback (G11): only for persons with no record of any item-36 concept, first ED-episode body temperature (item 35) > 38 C */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
hyper as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37162916
  union select 4178904
),
t36 as (
  select concept_id from hyper
  union select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 435371
  union select 3661548
),
r36 as (
  select co.person_id, co.condition_concept_id as c, 1 as ok
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from t36)
  union all
  select o.person_id, o.observation_concept_id,
         case when coalesce(o.value_as_concept_id, 0) in (select concept_id from neg)
                or coalesce(o.qualifier_concept_id, 0) in (select concept_id from neg)
                or coalesce(o.value_as_number, 1) = 0
                or coalesce(lower(trim(o.value_as_string)), '') in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none')
              then 0 else 1 end
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from t36)
  union all
  select m.person_id, m.measurement_concept_id,
         case when coalesce(m.value_as_concept_id, 0) in (select concept_id from neg)
                or coalesce(m.value_as_number, 1) = 0 then 0 else 1 end
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from t36)
),
temp as (
  select distinct on (m.person_id) m.person_id,
         case when m.unit_concept_id = 9289 then (m.value_as_number - 32) * 5 / 9 else m.value_as_number end as t
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = m.visit_occurrence_id
  where m.measurement_concept_id in (3020891, 3006322, 3022060, 3025085, 3025163, 3025926,
                                     4302666, 4143731, 4174894, 4188706, 4218834)
    and m.value_as_number is not null
    and m.measurement_date >= i.index_date
    and (m.visit_occurrence_id is null or vo.visit_start_date >= i.index_date)
  order by m.person_id, m.measurement_date, m.measurement_datetime, m.measurement_id
)
select r.person_id
from r36 r
where r.ok = 1 and r.c in (select concept_id from hyper)
union
select t.person_id
from temp t
where t.t > 38
  and not exists (select 1 from r36 r where r.person_id = t.person_id)
