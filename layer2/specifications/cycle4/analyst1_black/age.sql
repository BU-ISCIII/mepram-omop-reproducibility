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
         row_number() over (partition by x.person_id order by abs(x.dt - ix.index_date) nulls last, x.dt desc, x.val desc) as rn
  from (
    select o.person_id, o.value_as_number as val, o.observation_date as dt from @cdm.observation o
    where (o.observation_concept_id in (3022304, 3007191, 40766621, 4314456, 4265453)
           or o.observation_source_concept_id in (3022304, 3007191, 40766621, 4314456, 4265453, 40266879, 40567867))
      and o.value_as_number between 0 and 130 and coalesce(o.unit_concept_id, 0) in (0, 9448)
    union all
    select m.person_id, m.value_as_number, m.measurement_date from @cdm.measurement m
    where (m.measurement_concept_id in (3022304, 3007191, 40766621, 4314456, 4265453)
           or m.measurement_source_concept_id in (3022304, 3007191, 40766621, 4314456, 4265453, 40266879, 40567867))
      and m.value_as_number between 0 and 130 and coalesce(m.unit_concept_id, 0) in (0, 9448)
  ) x join ix on ix.person_id = x.person_id
),
calc as (
  select ix.person_id,
         case when ix.index_date is null then null
              when p.birth_datetime is not null then date_part('year', age(ix.index_date::timestamp, p.birth_datetime::date::timestamp))
              when p.year_of_birth is not null then date_part('year', age(ix.index_date::timestamp,
                   make_date(p.year_of_birth, coalesce(p.month_of_birth, 7), coalesce(p.day_of_birth, 1))::timestamp))
         end as age_calc
  from ix join @cdm.person p on p.person_id = ix.person_id
)
select c.person_id, cast(coalesce(r.val, c.age_calc) as numeric) as age
from calc c left join rec r on r.person_id = c.person_id and r.rn = 1
