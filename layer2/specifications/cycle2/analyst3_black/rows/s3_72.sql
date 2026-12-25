with idx as (
  select p.person_id, coalesce(e.d, a.d, op.d) as index_date, coalesce(e.vid, a.vid) as index_visit_id
  from @cdm.person p
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                          where ca.ancestor_concept_id in (9203, 262))
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) e on e.person_id = p.person_id
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) a on a.person_id = p.person_id
  left join (select op1.person_id, min(op1.observation_period_start_date) as d
             from @cdm.observation_period op1 group by op1.person_id) op on op.person_id = p.person_id
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632
),
mdroc as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37017134, 37018321, 37016308)
  union
  select c.concept_id from @cdm.concept c
  where c.concept_id in (36307673, 1621092, 1988251, 21491103, 3032808, 3034634, 3035240, 36311052, 4201099)
),
carrier as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
),
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 4214956
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 4124462, 45878582, 4272339,
                         45880729, 45878588, 4253629, 4032324, 4139623, 42530718, 4142856, 36307742, 763692, 4129922)
     or (c.domain_id in ('Meas Value', 'Observation') and c.concept_class_id in ('Answer', 'Qualifier Value')
         and lower(c.concept_name) in ('no', 'negative', 'absent', 'not detected', 'none', 'false', 'not present',
                                       'no growth', 'not isolated', 'unknown', 'never', 'known absent'))
),
lnk as (
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' when 36 then 'S' when 19 then 'C'
                                     when 10 then 'P' when 13 then 'D' when 17 then 'X' end as t1,
         fr.fact_id_1 as id1,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' when 36 then 'S' when 19 then 'C'
                                     when 10 then 'P' when 13 then 'D' when 17 then 'X' end as t2,
         fr.fact_id_2 as id2
  from @cdm.fact_relationship fr
  union all
  select 'M', m.measurement_id,
         case when m.meas_event_field_concept_id in (1147138, 1147729) then 'M'
              when m.meas_event_field_concept_id in (1147165, 1147762) then 'O'
              when m.meas_event_field_concept_id in (1147049, 1147822) then 'S'
              when m.meas_event_field_concept_id in (1147127, 1147663) then 'C'
              when m.meas_event_field_concept_id in (1147082, 1147810) then 'P'
              when m.meas_event_field_concept_id in (1147094, 1147707) then 'D'
              when m.meas_event_field_concept_id in (1147115, 1147693) then 'X' end,
         m.measurement_event_id
  from @cdm.measurement m where m.measurement_event_id is not null
  union all
  select 'O', o.observation_id,
         case when o.obs_event_field_concept_id in (1147138, 1147729) then 'M'
              when o.obs_event_field_concept_id in (1147165, 1147762) then 'O'
              when o.obs_event_field_concept_id in (1147049, 1147822) then 'S'
              when o.obs_event_field_concept_id in (1147127, 1147663) then 'C'
              when o.obs_event_field_concept_id in (1147082, 1147810) then 'P'
              when o.obs_event_field_concept_id in (1147094, 1147707) then 'D'
              when o.obs_event_field_concept_id in (1147115, 1147693) then 'X' end,
         o.observation_event_id
  from @cdm.observation o where o.observation_event_id is not null
),
lnk2 as (
  select l.t1, l.id1, l.t2, l.id2 from lnk l where l.t1 is not null and l.t2 is not null
  union
  select l.t2, l.id2, l.t1, l.id1 from lnk l where l.t1 is not null and l.t2 is not null
),
orgrow as (
  select 'M' as t, m.measurement_id as id, m.measurement_date as d from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
    and m.measurement_concept_id not in (select concept_id from mdroc)
  union all
  select 'O', o.observation_id, o.observation_date from @cdm.observation o
  where (o.value_as_concept_id in (select concept_id from org) or o.observation_concept_id in (select concept_id from org))
    and o.observation_concept_id not in (select concept_id from mdroc)
    and coalesce(o.value_as_concept_id, 0) not in (37017134, 37018321)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
canc as (
  select 'C' as t, co.condition_occurrence_id as id, co.person_id, co.condition_start_date as d, 1 as pos
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from carrier)
  union all
  select 'O', o.observation_id, o.person_id, o.observation_date,
         case when coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
               and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
               and coalesce(o.value_as_number, 1) <> 0
               and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')
              then 1 else 0 end
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carrier)
  union all
  select 'O', o.observation_id, o.person_id, o.observation_date, 1
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from hist)
    and o.value_as_concept_id in (select concept_id from carrier)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
c1 as (
  select a.t as at, a.id as aid, l.t2 as t, l.id2 as id from canc a join lnk2 l on l.t1 = a.t and l.id1 = a.id
),
cnear as (
  select c1.at, c1.aid, c1.t, c1.id from c1
  union
  select c1.at, c1.aid, l.t2, l.id2 from c1 join lnk2 l on l.t1 = c1.t and l.id1 = c1.id
),
corg as (
  select cn.at, cn.aid, min(r.d) as d from cnear cn join orgrow r on r.t = cn.t and r.id = cn.id
  group by cn.at, cn.aid
),
eff as (
  select a.person_id, coalesce(cg.d, a.d) as d
  from canc a left join corg cg on cg.at = a.t and cg.aid = a.id
  where a.pos = 1 or cg.aid is not null
)
select e.person_id from eff e join idx on idx.person_id = e.person_id
where e.d between idx.index_date - 365 and idx.index_date
