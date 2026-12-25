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
  select p.person_id,
         coalesce(v.visit_start_date, op.op_start) as index_date,
         v.visit_occurrence_id,
         v.visit_end_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296),
         (4253629), (4253746), (4157699), (45878588), (4139623), (42530718), (4142856), (4165520),
         (4272339), (45880729), (4129922), (45877986), (4160775), (4069590)
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
),
pos(concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438)
),
bct as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3005745, 3006673, 3053320, 3049876, 3009171,
                                   1470017, 1469621, 4107893, 1176227)
),
gct as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3002619, 3024461, 3033740, 3042936, 3000494, 3011298)
),
bsp as (
  select s.specimen_id
  from @cdm.specimen s
  where s.specimen_concept_id in (
    select ca.descendant_concept_id from @cdm.concept_ancestor ca
    where ca.ancestor_concept_id = 4001225)
),
lk0 as (
  select 21 as d1, cast(m.measurement_id as bigint) as id1,
         case when m.meas_event_field_concept_id in (1147049, 1147822) then 36
              when m.meas_event_field_concept_id in (1147138, 1147729) then 21
              when m.meas_event_field_concept_id in (1147165, 1147762) then 27
              when m.meas_event_field_concept_id in (1147127, 1147663) then 19
         end as d2,
         cast(m.measurement_event_id as bigint) as id2
  from @cdm.measurement m
  where m.measurement_event_id is not null
  union all
  select 27, cast(o.observation_id as bigint),
         case when o.obs_event_field_concept_id in (1147049, 1147822) then 36
              when o.obs_event_field_concept_id in (1147138, 1147729) then 21
              when o.obs_event_field_concept_id in (1147165, 1147762) then 27
              when o.obs_event_field_concept_id in (1147127, 1147663) then 19
         end,
         cast(o.observation_event_id as bigint)
  from @cdm.observation o
  where o.observation_event_id is not null
  union all
  select fr.domain_concept_id_1, cast(fr.fact_id_1 as bigint),
         fr.domain_concept_id_2, cast(fr.fact_id_2 as bigint)
  from @cdm.fact_relationship fr
),
lk as (
  select d1, id1, d2, id2 from lk0 where d2 is not null
  union
  select d2, id2, d1, id1 from lk0 where d2 is not null
),
bm as (
  select cast(m.measurement_id as bigint) as id
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bct)
),
cult as (
  select m.measurement_id, m.person_id, m.value_as_concept_id,
         case when m.value_as_concept_id in (select concept_id from org) then 1
              when m.value_as_concept_id in (select concept_id from pos) then 2
              else 0 end as vtype
  from @cdm.measurement m
  join ix on ix.person_id = m.person_id
  where (m.measurement_concept_id in (select concept_id from bct)
         or (m.measurement_concept_id in (select concept_id from gct)
             and exists (select 1 from lk
                         where lk.d1 = 21 and lk.id1 = m.measurement_id
                           and ((lk.d2 = 36 and lk.id2 in (select specimen_id from bsp))
                             or (lk.d2 = 21 and lk.id2 in (select id from bm))))))
    and (m.visit_occurrence_id = ix.visit_occurrence_id
         or (m.visit_occurrence_id is null and m.measurement_date >= ix.index_date))
),
orgm as (
  select c.measurement_id, c.person_id, c.value_as_concept_id
  from cult c
  where c.vtype = 1
),
posm as (
  select c.measurement_id, c.person_id
  from cult c
  where c.vtype = 2
    and not exists (select 1 from lk join orgm o2 on lk.d2 = 21 and lk.id2 = o2.measurement_id
                    where lk.d1 = 21 and lk.id1 = c.measurement_id)
),
orgnode as (
  select 27 as d, cast(o.observation_id as bigint) as id,
         case when o.observation_concept_id in (select concept_id from org)
              then o.observation_concept_id else o.value_as_concept_id end as organism_concept_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
     or o.value_as_concept_id in (select concept_id from org)
  union all
  select 21, cast(m.measurement_id as bigint), m.value_as_concept_id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
),
posorg as (
  select p.measurement_id, min(n.organism_concept_id) as organism_concept_id
  from posm p
  join lk on lk.d1 = 21 and lk.id1 = p.measurement_id
  join orgnode n on n.d = lk.d2 and n.id = lk.id2
  group by p.measurement_id
),
iso as (
  select 'm' || cast(o.measurement_id as varchar) as isolate_id, o.person_id,
         o.measurement_id, o.value_as_concept_id as organism_concept_id
  from orgm o
  union all
  select 'm' || cast(p.measurement_id as varchar), p.person_id, p.measurement_id, po.organism_concept_id
  from posm p
  left join posorg po on po.measurement_id = p.measurement_id
  where po.measurement_id is not null
     or (not exists (select 1 from orgm o3 where o3.person_id = p.person_id)
         and not exists (select 1 from posm p2 join posorg po2 on po2.measurement_id = p2.measurement_id
                         where p2.person_id = p.person_id))
),
mdr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 4249827, 44806682, 4083965, 1988251, 21491103,
                                   3032808, 3034634, 3035240, 3038950)
  union select 36307673
  union select 1621092
  union select 4249826
),
flag as (
  select 27 as d, cast(o.observation_id as bigint) as id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdr)
         or o.value_as_concept_id in (select concept_id from mdr))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown')
  union
  select 21, cast(m.measurement_id as bigint)
  from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdr)
         or m.value_as_concept_id in (select concept_id from mdr))
    and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
),
reach as (
  select i.isolate_id, 21 as d, cast(i.measurement_id as bigint) as id
  from iso i
  union
  select i.isolate_id, l1.d2, l1.id2
  from iso i
  join lk l1 on l1.d1 = 21 and l1.id1 = i.measurement_id
  union
  select i.isolate_id, l2.d2, l2.id2
  from iso i
  join lk l1 on l1.d1 = 21 and l1.id1 = i.measurement_id
  join lk l2 on l2.d1 = l1.d2 and l2.id1 = l1.id2
  where l1.d2 in (21, 27)
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select ca.descendant_concept_id
                                           from @cdm.concept_ancestor ca
                                           where ca.ancestor_concept_id = 4166716)
                 then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from reach r join flag f on f.d = r.d and f.id = r.id
                         where r.isolate_id = i.isolate_id) then 1 else 0 end as mdro
from iso i
