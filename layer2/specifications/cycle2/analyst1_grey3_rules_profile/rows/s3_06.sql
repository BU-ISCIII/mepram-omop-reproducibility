with ev as (
  select v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id, p.year_of_birth, p.month_of_birth, p.day_of_birth, p.birth_datetime,
         coalesce((select min(e.visit_start_date) from ev e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
rec_age as (
  select x.person_id, x.val,
         row_number() over (partition by x.person_id order by abs(x.d - i.index_date), x.rid) as rn
  from (
    select o.person_id, o.value_as_number as val, o.observation_date as d, o.observation_id as rid
    from @cdm.observation o
    where o.observation_concept_id in (3022304, 3007191, 3023631, 4314456, 4265453, 40766621)
      and o.value_as_number between 0 and 130
    union all
    select m.person_id, m.value_as_number, m.measurement_date, m.measurement_id
    from @cdm.measurement m
    where m.measurement_concept_id in (3022304, 3007191, 3023631, 4314456, 4265453, 40766621)
      and m.value_as_number between 0 and 130
  ) x join idx i on i.person_id = x.person_id
),
agev as (
  select i.person_id,
         coalesce(r.val::double precision,
                  case when i.birth_datetime is not null
                         then date_part('year', age(i.index_date, i.birth_datetime::date))
                       when i.month_of_birth is not null and i.day_of_birth is not null
                         then date_part('year', age(i.index_date, make_date(i.year_of_birth, i.month_of_birth, i.day_of_birth)))
                       else date_part('year', i.index_date) - i.year_of_birth end) as age
  from idx i left join rec_age r on r.person_id = i.person_id and r.rn = 1
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
rec65 as (
  select o.person_id,
         case when coalesce(o.value_as_concept_id, 0) in (select concept_id from neg)
                or coalesce(o.qualifier_concept_id, 0) in (select concept_id from neg)
                or coalesce(o.value_as_number, 1) = 0
                or lower(trim(coalesce(o.value_as_string, ''))) in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
              then 0 else 1 end as yes
  from @cdm.observation o
  where o.observation_concept_id = 4010349
)
select r.person_id from rec65 r where r.yes = 1
union
select a.person_id
from agev a
where a.age >= 66
  and not exists (select 1 from rec65 r where r.person_id = a.person_id and r.yes = 0)
