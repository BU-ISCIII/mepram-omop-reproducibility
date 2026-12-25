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
oa as (
  select distinct on (x.person_id) x.person_id, x.age
  from (
    select o.person_id, o.value_as_number as age, o.observation_date as d, o.observation_id as rid
    from @cdm.observation o
    where (o.observation_concept_id in (3022304, 4314456, 3007191, 3023631, 4265453)
           or o.observation_source_concept_id in (3022304, 4314456, 3007191, 3023631, 4265453))
      and o.value_as_number is not null
    union all
    select m.person_id, m.value_as_number, m.measurement_date, m.measurement_id
    from @cdm.measurement m
    where (m.measurement_concept_id in (3022304, 4314456, 3007191, 3023631, 4265453)
           or m.measurement_source_concept_id in (3022304, 4314456, 3007191, 3023631, 4265453))
      and m.value_as_number is not null
  ) x
  left join idx i on i.person_id = x.person_id
  order by x.person_id, abs(x.d - i.index_date) nulls last, x.rid
)
select i.person_id,
       cast(coalesce(oa.age,
            case when p.birth_datetime is not null
                   then date_part('year', age(i.index_date, cast(p.birth_datetime as date)))
                 when p.month_of_birth is not null and p.day_of_birth is not null
                   then date_part('year', age(i.index_date, make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)))
                 else date_part('year', i.index_date) - p.year_of_birth end) as numeric) as age
from idx i
join @cdm.person p on p.person_id = i.person_id
left join oa on oa.person_id = i.person_id
