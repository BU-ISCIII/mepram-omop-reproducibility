with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
rec as (
  select x.person_id, x.val,
         row_number() over (partition by x.person_id
                            order by abs(x.d - i.index_date) nulls last, x.id) as rn
  from (
    select o.person_id, o.value_as_number as val, o.observation_date as d, o.observation_id as id
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 3007191, 4265453)
      and o.value_as_number between 0 and 120
    union all
    select m.person_id, m.value_as_number, m.measurement_date, m.measurement_id
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 3007191, 4265453)
      and m.value_as_number between 0 and 120
  ) x
  left join idx i on i.person_id = x.person_id
),
agev as (
  select p.person_id,
         coalesce(r.val,
                  case when p.birth_datetime is not null
                       then extract(year from age(i.index_date, p.birth_datetime::date))
                       else extract(year from i.index_date) - p.year_of_birth
                            - case when p.month_of_birth is not null
                                    and (p.month_of_birth > extract(month from i.index_date)
                                         or (p.month_of_birth = extract(month from i.index_date)
                                             and coalesce(p.day_of_birth, 1) > extract(day from i.index_date)))
                                   then 1 else 0 end
                  end)::numeric as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
  left join rec r on r.person_id = p.person_id and r.rn = 1
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select person_id from agev where age >= 66
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id = 4010349
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown')
