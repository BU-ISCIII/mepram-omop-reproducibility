-- sofa.sql: SOFA score (item 48); 36684937 SNOMED SOFA, 1616852 LOINC SOFA Total Score, 1616328 LOINC SOFA panel (G13)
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
s as (
  select x.person_id, x.value,
         row_number() over (partition by x.person_id
                            order by abs(x.rec_date - i.index_date), x.pref, x.value desc) as rn
  from (
    select m.person_id, m.measurement_date as rec_date, m.value_as_number as value,
           case when m.measurement_concept_id = 1616328 then 2 else 1 end as pref
    from @cdm.measurement m
    where m.measurement_concept_id in (36684937, 1616852, 1616328)
      and m.value_as_number is not null
    union all
    select o.person_id, o.observation_date, o.value_as_number,
           case when o.observation_concept_id = 1616328 then 2 else 1 end
    from @cdm.observation o
    where o.observation_concept_id in (36684937, 1616852, 1616328)
      and o.value_as_number is not null
  ) x
  join idx i on i.person_id = x.person_id
)
select person_id, value
from s
where rn = 1
