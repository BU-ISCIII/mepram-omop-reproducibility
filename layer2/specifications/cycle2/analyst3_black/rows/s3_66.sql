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
inf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 4181583,
                                   81902, 192964, 198199, 195588, 4311853,
                                   4028389, 4175297, 255848, 4173813,
                                   4028062, 196152, 3655135, 195856, 192956,
                                   201093, 4320030, 435613, 4029043, 4028864,
                                   4181811, 4149606, 4326841, 4258835,
                                   4044878, 4283893, 372328, 4226263, 4234533,
                                   4028265, 4134889, 4119460,
                                   72410, 4180167, 4262590, 141663,
                                   4028070, 4029499, 435785,
                                   4193988, 4129391, 199067, 4200518)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 132797, 196236, 132736, 4280828)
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
mpos as (
  select 'M' as t, m.measurement_id as id, m.person_id from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from mdroc)
     or (m.measurement_concept_id in (select concept_id from mdroc)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
  union all
  select 'O', o.observation_id, o.person_id from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and (o.value_as_concept_id in (select concept_id from mdroc)
         or (o.observation_concept_id in (select concept_id from mdroc)
             and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
             and coalesce(o.value_as_number, 1) <> 0
             and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')))
  union all
  select 'C', co.condition_occurrence_id, co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from mdroc)
),
anc as (
  select 'C' as t, co.condition_occurrence_id as id
  from @cdm.condition_occurrence co join idx on idx.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf) and co.condition_start_date < idx.index_date
  union all
  select 'O', o.observation_id
  from @cdm.observation o join idx on idx.person_id = o.person_id
  where o.observation_concept_id in (select concept_id from inf)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')
    and o.observation_date < idx.index_date
  union all
  select 'O', o.observation_id
  from @cdm.observation o join idx on idx.person_id = o.person_id
  where o.observation_concept_id in (select concept_id from hist)
    and o.value_as_concept_id in (select concept_id from inf)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and o.observation_date <= idx.index_date
),
b1 as (
  select l.t2 as t, l.id2 as id from anc a join lnk2 l on l.t1 = a.t and l.id1 = a.id
),
bnear as (
  select a.t, a.id from anc a
  union
  select b1.t, b1.id from b1
  union
  select l.t2, l.id2 from b1 join lnk2 l on l.t1 = b1.t and l.id1 = b1.id
),
porg as (
  select 'M' as t, m.measurement_id as id
  from @cdm.measurement m join idx on idx.person_id = m.person_id
  where m.value_as_concept_id in (select concept_id from org)
    and m.measurement_concept_id not in (select concept_id from mdroc)
    and m.measurement_date < idx.index_date
    and m.visit_occurrence_id is distinct from idx.index_visit_id
  union all
  select 'O', o.observation_id
  from @cdm.observation o join idx on idx.person_id = o.person_id
  where (o.value_as_concept_id in (select concept_id from org) or o.observation_concept_id in (select concept_id from org))
    and o.observation_concept_id not in (select concept_id from mdroc)
    and coalesce(o.value_as_concept_id, 0) not in (37017134, 37018321)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and o.observation_date < idx.index_date
    and o.visit_occurrence_id is distinct from idx.index_visit_id
),
canc as (
  select 'C' as t, co.condition_occurrence_id as id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from carrier)
  union all
  select 'O', o.observation_id from @cdm.observation o
  where o.observation_concept_id in (select concept_id from carrier)
     or (o.observation_concept_id in (select concept_id from hist)
         and o.value_as_concept_id in (select concept_id from carrier))
),
p1 as (
  select p.t as pt, p.id as pid, l.t2 as t, l.id2 as id from porg p join lnk2 l on l.t1 = p.t and l.id1 = p.id
),
pnear as (
  select p.t as pt, p.id as pid, p.t as t, p.id as id from porg p
  union
  select p1.pt, p1.pid, p1.t, p1.id from p1
  union
  select p1.pt, p1.pid, l.t2, l.id2 from p1 join lnk2 l on l.t1 = p1.t and l.id1 = p1.id
),
pcar as (
  select distinct pn.pt, pn.pid from pnear pn join canc c on c.t = pn.t and c.id = pn.id
)
select mp.person_id from mpos mp
where (mp.t, mp.id) in (select bn.t, bn.id from bnear bn)
union
select mp.person_id from mpos mp
where (mp.t, mp.id) in (select pn.t, pn.id from pnear pn
                        where (pn.pt, pn.pid) not in (select pc.pt, pc.pid from pcar pc))
