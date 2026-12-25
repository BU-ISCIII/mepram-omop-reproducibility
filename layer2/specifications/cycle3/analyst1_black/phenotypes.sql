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
  select 'm' || cast(o.measurement_id as varchar) as isolate_id, o.person_id, o.measurement_id
  from orgm o
  union all
  select 'm' || cast(p.measurement_id as varchar), p.person_id, p.measurement_id
  from posm p
  left join posorg po on po.measurement_id = p.measurement_id
  where po.measurement_id is not null
     or (not exists (select 1 from orgm o3 where o3.person_id = p.person_id)
         and not exists (select 1 from posm p2 join posorg po2 on po2.measurement_id = p2.measurement_id
                         where p2.person_id = p.person_id))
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
),
ph(phenotype, ancestor_concept_id) as (
  values (1, 37042456), (1, 37062236), (1, 3967595), (1, 40657747), (1, 37074113), (1, 37052798),
         (1, 37025233), (1, 40657990), (1, 37022723), (1, 37074416), (1, 3009403), (1, 3025242),
         (2, 37060998), (2, 37048071), (2, 40657946), (2, 37025855), (2, 37037014), (2, 40657979),
         (2, 37037161), (2, 37056748), (2, 3967398), (2, 40657802), (2, 3009016), (2, 3004705),
         (3, 37042923), (3, 37022718), (3, 40658078), (3, 3014271),
         (4, 37038447), (4, 37064938), (4, 3967504), (4, 1260249), (4, 3035366),
         (5, 37055082), (5, 37076778), (5, 3967555), (5, 3022324),
         (6, 37050543), (6, 37028666), (6, 37024000), (6, 3967472), (6, 40657820), (6, 37030670),
         (6, 37028783), (6, 37071016), (6, 3967634), (6, 40657795), (6, 3025361), (6, 3027141),
         (7, 37022081), (7, 37063367), (7, 37067791), (7, 3967667), (7, 40657783), (7, 3006072),
         (8, 37061061), (8, 37042037), (8, 3967521), (8, 40657813), (8, 3024521),
         (9, 37048138), (9, 37046504), (9, 1260264), (9, 3967436), (9, 40657836), (9, 3023143),
         (10, 37070099), (10, 37052071), (10, 37053769), (10, 3967285), (10, 40657944), (10, 3009196),
         (11, 37071989), (11, 3967502), (11, 43533627),
         (12, 37075895), (12, 3967281), (12, 43533628)
),
phc as (
  select ph.phenotype, ca.descendant_concept_id as concept_id
  from ph
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = ph.ancestor_concept_id
  union
  select ph.phenotype, ph.ancestor_concept_id
  from ph
),
res(concept_id) as (
  values (4148441), (45878594), (1075633)
),
phnode as (
  select phc.phenotype, 21 as d, cast(m.measurement_id as bigint) as id
  from @cdm.measurement m
  join phc on phc.concept_id = m.measurement_concept_id
  where m.value_as_concept_id in (select concept_id from res)
     or (coalesce(m.value_as_concept_id, 0) = 0
         and coalesce(m.value_as_number, 1) <> 0
         and lower(coalesce(m.value_source_value, '')) not in
             ('s', 'i', 'susceptible', 'sensible', 'intermediate', '0', 'no', 'n', 'negative', 'false'))
  union
  select phc.phenotype, 27, cast(o.observation_id as bigint)
  from @cdm.observation o
  join phc on phc.concept_id = o.observation_concept_id
  where o.value_as_concept_id in (select concept_id from res)
     or (coalesce(o.value_as_concept_id, 0) = 0
         and coalesce(o.value_as_number, 1) <> 0
         and lower(coalesce(o.value_as_string, '')) not in
             ('s', 'i', 'susceptible', 'sensible', 'intermediate', '0', 'no', 'n', 'negative', 'false'))
)
select distinct r.isolate_id, p.phenotype
from reach r
join phnode p on p.d = r.d and p.id = r.id
