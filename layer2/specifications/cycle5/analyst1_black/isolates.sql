/* Blood-culture isolates of the ED episode (items 95, 97, 98); aetiology per rows.csv; MDRO per item 98 or linked phenotype (G3, G10, G11) */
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
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632 and ca.descendant_concept_id not in (37017134, 4249826)
),
bspec as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225
  union select 4001225
),
bctest as (
  select unnest(array[3023368, 3053320, 3049876, 3005745, 3027095, 3017348, 3017879, 3004730, 3007827,
                      3006673, 3027759, 3024543, 3009171, 1470017, 1469621]) as concept_id
),
culttest as (
  select concept_id from bctest
  union select unnest(array[3002619, 3024461, 3013867, 3033740, 3042936, 46235829, 3000494])
),
carrier as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
),
fr as (
  select case f.domain_concept_id_1 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t1,
         f.fact_id_1::bigint as id1,
         case f.domain_concept_id_2 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t2,
         f.fact_id_2::bigint as id2
  from @cdm.fact_relationship f
),
evl as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         split_part(c.concept_name, '.', 1) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join @cdm.concept c on c.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation', o.observation_id::bigint, split_part(c.concept_name, '.', 1), o.observation_event_id::bigint
  from @cdm.observation o join @cdm.concept c on c.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select split_part(c.concept_name, '.', 1), ee.event_id::bigint, 'episode', ee.episode_id::bigint
  from @cdm.episode_event ee join @cdm.concept c on c.concept_id = ee.episode_event_field_concept_id
),
lk as (
  select t1, id1, t2, id2 from fr
  union select t2, id2, t1, id1 from fr
  union select t1, id1, t2, id2 from evl
  union select t2, id2, t1, id1 from evl
),
node as (
  select 'specimen'::text as t, s.specimen_id::bigint as id, s.specimen_concept_id as c, null::integer as val,
         null::numeric as num, s.specimen_date as d, null::bigint as v
  from @cdm.specimen s
  union all
  select 'measurement', m.measurement_id::bigint, m.measurement_concept_id, m.value_as_concept_id,
         m.value_as_number::numeric, m.measurement_date, m.visit_occurrence_id::bigint
  from @cdm.measurement m
  union all
  select 'observation', o.observation_id::bigint, o.observation_concept_id, o.value_as_concept_id,
         o.value_as_number::numeric, o.observation_date, o.visit_occurrence_id::bigint
  from @cdm.observation o
  union all
  select 'condition_occurrence', co.condition_occurrence_id::bigint, co.condition_concept_id, null::integer,
         null::numeric, co.condition_start_date, co.visit_occurrence_id::bigint
  from @cdm.condition_occurrence co
),
iso0 as (
  select 'M' || m.measurement_id as isolate_id, 'measurement'::text as t, m.measurement_id::bigint as id,
         m.person_id, m.value_as_concept_id as organism_concept_id, m.measurement_concept_id as test_id,
         m.measurement_date as d, m.visit_occurrence_id::bigint as v
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 'O' || o.observation_id, 'observation', o.observation_id::bigint, o.person_id,
         o.observation_concept_id, null::integer, o.observation_date, o.visit_occurrence_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
),
nb1 as (
  select i.isolate_id, l.t2 as t, l.id2 as id
  from iso0 i join lk l on l.t1 = i.t and l.id1 = i.id
),
hubn as (select t, id, count(distinct isolate_id) as n from nb1 group by t, id),
nb2 as (
  select n1.isolate_id, l.t2 as t, l.id2 as id, n1.t as hub_t, h.n as hub_n
  from nb1 n1
  join hubn h on h.t = n1.t and h.id = n1.id
  join lk l on l.t1 = n1.t and l.id1 = n1.id
  where not exists (select 1 from iso0 j where j.t = n1.t and j.id = n1.id)
    and not exists (select 1 from iso0 j where j.t = l.t2 and j.id = l.id2)
),
ctx as (
  select x.isolate_id, n.t, n.c, n.val, n.d, n.v
  from (select isolate_id, t, id from nb1
        union select isolate_id, t, id from nb2 where hub_t <> 'episode' or hub_n = 1) x
  join node n on n.t = x.t and n.id = x.id
),
iso as (
  select i.isolate_id, i.person_id, i.organism_concept_id
  from iso0 i
  join idx on idx.person_id = i.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = i.v
  where (i.test_id in (select concept_id from bctest)
         or exists (select 1 from ctx x where x.isolate_id = i.isolate_id
                    and ((x.t = 'specimen' and x.c in (select concept_id from bspec))
                         or (x.t = 'measurement' and x.c in (select concept_id from bctest)))))
    and not exists (select 1 from ctx x where x.isolate_id = i.isolate_id and x.t = 'measurement'
                    and x.c in (select concept_id from culttest) and x.val in (select concept_id from neg))
    and not exists (select 1 from ctx x where x.isolate_id = i.isolate_id
                    and ((x.t = 'condition_occurrence' and x.d < idx.index_date)
                         or (x.t = 'observation' and (x.c in (1340204, 4214956)
                                                      or x.c in (select concept_id from carrier)))))
    and (i.d >= idx.index_date
         or i.test_id in (select concept_id from bctest)
         or exists (select 1 from ctx x where x.isolate_id = i.isolate_id and x.t = 'measurement'
                    and x.c in (select concept_id from bctest)))
    and (vo.visit_start_date >= idx.index_date
         or (i.v is null and exists (select 1 from ctx x join @cdm.visit_occurrence v2 on v2.visit_occurrence_id = x.v
                                     where x.isolate_id = i.isolate_id and v2.visit_start_date >= idx.index_date))
         or (i.v is null and i.d >= idx.index_date
             and not exists (select 1 from @cdm.measurement m2
                             where m2.person_id = i.person_id and m2.visit_occurrence_id is not null)))
    and not exists (select 1 from lk l join iso0 j on j.t = l.t2 and j.id = l.id2
                    where l.t1 = i.t and l.id1 = i.id and j.organism_concept_id = i.organism_concept_id
                      and j.isolate_id < i.isolate_id)
),
att as (
  select x.isolate_id, n.t, n.c, n.val, n.num
  from (select n1.isolate_id, n1.t, n1.id from nb1 n1
         where not exists (select 1 from iso0 j where j.t = n1.t and j.id = n1.id)
        union select isolate_id, t, id from nb2 where hub_n = 1) x
  join node n on n.t = x.t and n.id = x.id
),
entero as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716
),
mdr as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37017134
),
phen as (
  select * from (values (3009403, 1), (3025242, 1), (3024831, 1), (3009016, 2), (3004705, 2), (3023852, 2),
                        (3014271, 3), (3035366, 4), (3022324, 5), (3025361, 6), (3027141, 6), (3006072, 7),
                        (3024521, 8), (3023143, 9), (3009196, 10), (43533627, 11), (43533628, 12)) as p(concept_id, phenotype)
),
nores as (
  select concept_id from neg
  union select unnest(array[4038110, 36210475, 4307105, 45884178, 4043352, 45881795, 1472220])
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select concept_id from entero) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when i.organism_concept_id in (select concept_id from mdr)
              or exists (select 1 from att a
                         where a.isolate_id = i.isolate_id
                           and ((a.c in (37017134, 4249826, 1988251, 21491103, 3032808, 3034634, 3035240, 37016308, 4249827)
                                 and coalesce(a.val, 0) not in (select concept_id from nores)
                                 and coalesce(a.num, 1) <> 0)
                                or a.val in (select concept_id from mdr)
                                or a.val in (36307673, 1621092)
                                or (a.t in ('measurement', 'observation')
                                    and a.c in (select concept_id from phen)
                                    and coalesce(a.val, 0) not in (select concept_id from nores))))
            then 1 else 0 end as mdro
from iso i
