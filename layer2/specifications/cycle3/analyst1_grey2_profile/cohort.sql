with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when e.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join ed_vc e on e.concept_id = vo.visit_concept_id
),
op as (
  select op1.person_id, min(op1.observation_period_start_date) as op_start
  from @cdm.observation_period op1
  group by op1.person_id
),
ix as (
  select p.person_id,
         coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296),
         (4253629), (4253746), (4157699), (45878588), (4139623), (42530718), (4142856), (4165520),
         (4272339), (45880729), (4129922), (45877986), (4160775), (4069590)
),
sep as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 132797
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id = 196236)
),
sepsis_p as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sep)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
),
pos(concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438), (4188539), (45877994)
),
bct as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3005745, 3006673, 3053320, 3049876, 3009171,
                                   1470017, 1469621, 4107893, 1176227)
),
bcp as (
  select m.person_id
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bct)
    and m.value_as_concept_id in (select concept_id from pos)
)
select ix.person_id,
       ix.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = ix.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcp b where b.person_id = ix.person_id) then 1 else 0 end as bc_positive
from ix
