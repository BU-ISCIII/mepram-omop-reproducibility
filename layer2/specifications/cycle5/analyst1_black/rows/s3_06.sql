/* s3_06 Over 65: item-8 record (4010349 Age more than 65 years) if present, else age >= 66 at the index date (G11) */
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
agobs as (
  select distinct on (x.person_id) x.person_id, x.val
  from (select o.person_id, o.observation_date as d, o.observation_id::bigint as id, o.value_as_number::numeric as val
        from @cdm.observation o
        where o.observation_concept_id in (3022304, 3007191, 4314456) and o.value_as_number is not null
        union all
        select m.person_id, m.measurement_date, m.measurement_id::bigint, m.value_as_number::numeric
        from @cdm.measurement m
        where m.measurement_concept_id in (3022304, 3007191, 4314456) and m.value_as_number is not null) x
  order by x.person_id, x.d, x.id
),
agecalc as (
  select p.person_id,
         coalesce(a.val,
                  case when p.birth_datetime is not null
                         then date_part('year', age(i.index_date::timestamp, p.birth_datetime))::numeric
                       when p.month_of_birth is not null and p.day_of_birth is not null
                         then date_part('year', age(i.index_date::timestamp,
                                        make_date(p.year_of_birth, p.month_of_birth, p.day_of_birth)::timestamp))::numeric
                       else (extract(year from i.index_date) - p.year_of_birth)::numeric end) as age
  from @cdm.person p
  join idx i on i.person_id = p.person_id
  left join agobs a on a.person_id = p.person_id
),
o65 as (
  select o.person_id,
         max(case when coalesce(o.value_as_concept_id, 0) in (select concept_id from neg)
                    or coalesce(o.qualifier_concept_id, 0) in (select concept_id from neg)
                    or coalesce(o.value_as_number, 1) = 0
                    or coalesce(lower(trim(o.value_as_string)), '') in ('0', 'no', 'n', 'false')
                  then 0 else 1 end) as yes
  from @cdm.observation o
  where o.observation_concept_id = 4010349
  group by o.person_id
)
select a.person_id
from agecalc a
left join o65 on o65.person_id = a.person_id
where coalesce(o65.yes = 1, a.age >= 66)
