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
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 4124462, 45878582, 4272339,
                         45880729, 45878588, 4253629, 4032324, 4139623, 42530718, 4142856, 36307742, 763692, 4129922)
     or (c.domain_id in ('Meas Value', 'Observation') and c.concept_class_id in ('Answer', 'Qualifier Value')
         and lower(c.concept_name) in ('no', 'negative', 'absent', 'not detected', 'none', 'false', 'not present',
                                       'no growth', 'not isolated', 'unknown', 'never', 'known absent'))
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
bctest as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3005745, 3006673, 3045060, 3045264, 4107893)
),
cult as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3005745, 3006673, 3045060, 3045264, 4107893, 3002619, 3024461, 3013867,
                                   3011298, 3042936, 3000494, 4189544, 4016945)
),
bspec as (
  select s.specimen_id from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                  where ca.ancestor_concept_id = 4001225)
),
lnk as (
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' when 36 then 'S' when 19 then 'C'
              when 10 then 'P' else 'X' end as t1, fr.fact_id_1 as id1,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' when 36 then 'S' when 19 then 'C'
              when 10 then 'P' else 'X' end as t2, fr.fact_id_2 as id2
  from @cdm.fact_relationship fr
  union
  select 'M', m.measurement_id,
         case when m.meas_event_field_concept_id in (1147138, 1147729) then 'M'
              when m.meas_event_field_concept_id in (1147165, 1147762) then 'O'
              when m.meas_event_field_concept_id in (1147049, 1147822) then 'S'
              when m.meas_event_field_concept_id in (1147127, 1147663) then 'C'
              when m.meas_event_field_concept_id in (1147082, 1147810) then 'P' else 'X' end,
         m.measurement_event_id
  from @cdm.measurement m where m.measurement_event_id is not null
  union
  select 'O', o.observation_id,
         case when o.obs_event_field_concept_id in (1147138, 1147729) then 'M'
              when o.obs_event_field_concept_id in (1147165, 1147762) then 'O'
              when o.obs_event_field_concept_id in (1147049, 1147822) then 'S'
              when o.obs_event_field_concept_id in (1147127, 1147663) then 'C'
              when o.obs_event_field_concept_id in (1147082, 1147810) then 'P' else 'X' end,
         o.observation_event_id
  from @cdm.observation o where o.observation_event_id is not null
),
lnk2 as (
  select t1, id1, t2, id2 from lnk
  union
  select t2, id2, t1, id1 from lnk
),
bcr as (
  select m.measurement_id, m.person_id, m.value_as_concept_id, m.value_as_number
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where (m.measurement_concept_id in (select concept_id from bctest)
         or ((m.measurement_concept_id in (select concept_id from cult)
              or (m.value_as_concept_id in (select concept_id from org)
                  and m.measurement_concept_id not in (select concept_id from mdroc)))
             and exists (select 1 from lnk2 l join bspec s on s.specimen_id = l.id2
                         where l.t1 = 'M' and l.id1 = m.measurement_id and l.t2 = 'S')))
    and not (coalesce(m.measurement_date < i.index_date, false)
             and m.visit_occurrence_id is distinct from i.index_visit_id)
),
orgrow as (
  select 'M' as t, m.measurement_id as id, m.person_id, m.value_as_concept_id as organism_concept_id,
         m.measurement_date as d, m.visit_occurrence_id as v
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
    and m.measurement_concept_id not in (select concept_id from mdroc)
  union all
  select 'O', o.observation_id, o.person_id,
         case when o.value_as_concept_id in (select concept_id from org) then o.value_as_concept_id
              else o.observation_concept_id end,
         o.observation_date, o.visit_occurrence_id
  from @cdm.observation o
  where (o.value_as_concept_id in (select concept_id from org) or o.observation_concept_id in (select concept_id from org))
    and o.observation_concept_id not in (select concept_id from mdroc)
    and coalesce(o.value_as_concept_id, 0) not in (37017134, 37018321)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
),
i1 as (
  select 'M' || b.measurement_id as isolate_id, 'M' as src_t, b.measurement_id as src_id, b.person_id,
         b.value_as_concept_id as organism_concept_id, cast(null as bigint) as bcr_id
  from bcr b
  where b.value_as_concept_id in (select concept_id from org)
),
i2 as (
  select distinct on (r.t, r.id) r.t || r.id as isolate_id, r.t as src_t, r.id as src_id, r.person_id,
         r.organism_concept_id, b.measurement_id as bcr_id
  from orgrow r
  join lnk2 l on l.t1 = r.t and l.id1 = r.id and l.t2 = 'M'
  join bcr b on b.measurement_id = l.id2
  where coalesce(b.value_as_concept_id, 0) not in (select concept_id from org)
    and not (r.t = 'M' and r.id in (select src_id from i1))
  order by r.t, r.id, b.measurement_id
),
i2b as (
  select distinct on (r.id) 'O' || r.id as isolate_id, 'O' as src_t, r.id as src_id, r.person_id,
         r.organism_concept_id, cast(null as bigint) as bcr_id
  from orgrow r
  join idx i on i.person_id = r.person_id
  join lnk2 l on l.t1 = 'O' and l.id1 = r.id and l.t2 = 'S'
  join bspec s on s.specimen_id = l.id2
  where r.t = 'O'
    and not (coalesce(r.d < i.index_date, false) and r.v is distinct from i.index_visit_id)
    and not exists (select 1 from lnk2 l2
                    where l2.t1 = 'O' and l2.id1 = r.id and l2.t2 = 'M' and l2.id2 in (select src_id from i1))
    and ('O' || r.id) not in (select isolate_id from i2)
  order by r.id
),
iorg as (
  select * from i1
  union all
  select * from i2
  union all
  select * from i2b
),
i3 as (
  select 'M' || b.measurement_id as isolate_id, 'M' as src_t, b.measurement_id as src_id, b.person_id,
         cast(null as integer) as organism_concept_id, cast(null as bigint) as bcr_id
  from bcr b
  where (b.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 36032835, 4188539, 45877994, 4181412, 45879438)
         or (coalesce(b.value_as_concept_id, 0) = 0 and b.value_as_number = 1))
    and b.person_id not in (select person_id from iorg)
),
iso as (
  select * from iorg
  union all
  select * from i3
),
anc as (
  select isolate_id, src_t as t, src_id as id from iso
  union
  select isolate_id, 'M', bcr_id from iso where bcr_id is not null
),
anc2 as (
  select isolate_id, t, id from anc
  union
  select a.isolate_id, 'S', l.id2 from anc a join lnk2 l on l.t1 = a.t and l.id1 = a.id and l.t2 = 'S'
),
rel as (
  select a.isolate_id, l.t2 as t, l.id2 as id
  from anc2 a join lnk2 l on l.t1 = a.t and l.id1 = a.id
  where l.t2 in ('M', 'O', 'C')
  union
  select isolate_id, t, id from anc
),
mdro_iso as (
  select r.isolate_id from rel r join @cdm.measurement m on m.measurement_id = r.id
  where r.t = 'M'
    and (m.value_as_concept_id in (select concept_id from mdroc)
         or (m.measurement_concept_id in (select concept_id from mdroc)
             and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
             and coalesce(m.value_as_number, 1) <> 0))
  union
  select r.isolate_id from rel r join @cdm.observation o on o.observation_id = r.id
  where r.t = 'O'
    and (o.value_as_concept_id in (select concept_id from mdroc)
         or (o.observation_concept_id in (select concept_id from mdroc)
             and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
             and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
             and coalesce(o.value_as_number, 1) <> 0))
  union
  select r.isolate_id from rel r join @cdm.condition_occurrence co on co.condition_occurrence_id = r.id
  where r.t = 'C' and co.condition_concept_id in (select concept_id from mdroc)
  union
  select iso.isolate_id from iso
  where iso.organism_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                    where ca.ancestor_concept_id = 37017134)
)
select iso.isolate_id,
       iso.person_id,
       iso.organism_concept_id,
       case when iso.organism_concept_id = 4011683 then 'Escherichia coli'
            when iso.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when iso.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when iso.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when iso.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when iso.organism_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                             where ca.ancestor_concept_id = 4166716) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when iso.isolate_id in (select isolate_id from mdro_iso) then 1 else 0 end as mdro
from iso
