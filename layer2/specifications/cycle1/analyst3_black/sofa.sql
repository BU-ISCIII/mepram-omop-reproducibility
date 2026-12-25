with ed as (
  select v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
sc as (
  select m.person_id, m.value_as_number as value, m.measurement_date as dt,
         case when m.measurement_concept_id in (1616852, 36684937) then 1 else 2 end as pr, m.measurement_id::bigint as id
  from @cdm.measurement m
  where m.measurement_concept_id in (1616852, 36684937, 1616328) and m.value_as_number between 0 and 24
  union all
  select o.person_id, o.value_as_number, o.observation_date,
         case when o.observation_concept_id in (1616852, 36684937) then 1 else 2 end, o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (1616852, 36684937, 1616328) and o.value_as_number between 0 and 24
)
select person_id, value from (
  select sc.person_id, sc.value,
         row_number() over (partition by sc.person_id order by sc.pr, abs(sc.dt - i.index_date), sc.id desc) as rn
  from sc join idx i on i.person_id = sc.person_id) z
where rn = 1
