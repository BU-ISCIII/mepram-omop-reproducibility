with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date, vo.visit_end_date,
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
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date,
         v.visit_occurrence_id, v.visit_end_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
unk(concept_id) as (
  values (432250), (432545), (4327875), (44790687)
),
oth as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 4220328, 4311853, 195588, 198199,
                                   4175297, 255848, 4028389,
                                   4028062, 196152,
                                   3655135, 195856, 192956, 198809,
                                   4320030, 201093, 4029043, 435613,
                                   4258835, 4149606, 42537043,
                                   4181583, 4044878, 372328, 4283893, 4226263,
                                   4028265, 441589,
                                   72410, 4262590, 141663,
                                   4028070, 435785,
                                   4193988, 4129391, 199067, 4021397)
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id = 4291005)
  union select 4170143
  union select 1076394
  union select 1077006
  union select 37395591
  union select 4193176
),
ep as (
  select co.person_id, co.condition_concept_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.condition_start_date >= ix.index_date
    and (co.visit_occurrence_id = ix.visit_occurrence_id
         or (co.visit_occurrence_id is null
             and co.condition_start_date <= coalesce(ix.visit_end_date, ix.index_date) + 1))
    and coalesce(co.condition_status_concept_id, 0) <> 32906
),
eu as (
  select distinct ep.person_id
  from ep
  where ep.condition_concept_id in (select concept_id from unk)
),
eo as (
  select distinct ep.person_id
  from ep
  where ep.condition_concept_id in (select concept_id from oth)
)
select eu.person_id
from eu
union
select p.person_id
from @cdm.person p
where not exists (select 1 from eu)
  and exists (select 1 from eo)
  and not exists (select 1 from eo where eo.person_id = p.person_id)
