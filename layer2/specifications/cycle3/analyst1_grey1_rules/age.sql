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
bd as (
  select p.person_id,
         case when p.month_of_birth is not null and p.day_of_birth is not null
              then make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)
              else coalesce(cast(p.birth_datetime as date),
                            make_date(p.year_of_birth, coalesce(p.month_of_birth, 1), 1))
         end as birth_date
  from @cdm.person p
)
select bd.person_id,
       cast(extract(year from age(cast(ix.index_date as timestamp),
                                  cast(bd.birth_date as timestamp))) as numeric) as age
from bd
join ix on ix.person_id = bd.person_id
where ix.index_date is not null
  and bd.birth_date is not null
