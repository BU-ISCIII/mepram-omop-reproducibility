with
ix as (
  select p.person_id, v.visit_occurrence_id as ed_visit_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262)
                    or vo.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
                  then 0 else 1 end, vo.visit_start_date, vo.visit_occurrence_id
    limit 1) v on true
  left join (select person_id, min(observation_period_start_date) as op_start from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470)),
pos(concept_id) as (values (9191),(45884084),(4188539),(45877994),(4126681),(4181412)),
org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632),
car as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828),
bct(concept_id) as (values (3023368),(3005745),(3006673),(3027095),(3017348),(3017879),(3004730),(3007827),(3027759),(3024543),(3049876),(3053320),(3045060),(3045264),(1175306),(1175374),(3009171),(1470017),(1469621),(4107893),(4016944),(37392838),(40313811),(40335512)),
gct(concept_id) as (values (3002619),(3024461),(3013867),(4189544),(3042936)),
bsp as (
  select s.specimen_id from @cdm.specimen s
  where s.specimen_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4001225)
),
lnk as (
  select 21 as d1, m.measurement_id as id1,
         case when m.meas_event_field_concept_id in (1147138, 1147729) then 21
              when m.meas_event_field_concept_id in (1147165, 1147762) then 27
              else 36 end as d2,
         m.measurement_event_id as id2
  from @cdm.measurement m
  where m.measurement_event_id is not null
    and m.meas_event_field_concept_id in (1147138, 1147729, 1147165, 1147762, 1147049, 1147822)
  union all
  select 27, o.observation_id,
         case when o.obs_event_field_concept_id in (1147138, 1147729) then 21
              when o.obs_event_field_concept_id in (1147165, 1147762) then 27
              else 36 end,
         o.observation_event_id
  from @cdm.observation o
  where o.observation_event_id is not null
    and o.obs_event_field_concept_id in (1147138, 1147729, 1147165, 1147762, 1147049, 1147822)
  union all
  select fr.domain_concept_id_1, fr.fact_id_1, fr.domain_concept_id_2, fr.fact_id_2
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (21, 27, 36) and fr.domain_concept_id_2 in (21, 27, 36)
),
edge as (
  select l.d1, l.id1, l.d2, l.id2 from lnk l
  union
  select l.d2, l.id2, l.d1, l.id1 from lnk l
),
bcm as (
  select m.measurement_id as id, m.person_id, m.value_as_concept_id as val,
         case when m.value_as_concept_id in (select concept_id from org) then 1 else 0 end as has_org,
         case when m.measurement_concept_id in (select concept_id from bct) or m.measurement_source_concept_id in (select concept_id from bct)
                or m.measurement_concept_id in (select concept_id from gct) or m.measurement_source_concept_id in (select concept_id from gct)
              then 1 else 0 end as is_culture
  from @cdm.measurement m join ix on ix.person_id = m.person_id
  where coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(m.value_as_number, 1) <> 0
    and (m.measurement_concept_id in (select concept_id from bct)
         or m.measurement_source_concept_id in (select concept_id from bct)
         or ((m.visit_occurrence_id = ix.ed_visit_id or (m.visit_occurrence_id is null and m.measurement_date >= ix.index_date))
             and exists (select 1 from edge e join bsp on bsp.specimen_id = e.id2
                         where e.d1 = 21 and e.id1 = m.measurement_id and e.d2 = 36)))
),
orgrow as (
  select 21 as dom, m.measurement_id as id, m.person_id, m.value_as_concept_id as organism,
         m.visit_occurrence_id as vid, m.measurement_date as d
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id, o.person_id,
         case when o.observation_concept_id in (select concept_id from org) then o.observation_concept_id else o.value_as_concept_id end,
         o.visit_occurrence_id, o.observation_date
  from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from org) and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
         or (o.value_as_concept_id in (select concept_id from org) and o.observation_concept_id not in (select concept_id from car)))
),
iso_row as (
  select 'M' || b.id::text as isolate_id, b.person_id, b.val as organism_concept_id, 21 as dom, b.id as rid, b.id as pid
  from bcm b
  where b.has_org = 1
  union
  select case when g.dom = 21 then 'M' else 'O' end || g.id::text, g.person_id, g.organism, g.dom, g.id, b.id
  from bcm b
  join edge e on e.d1 = 21 and e.id1 = b.id
  join orgrow g on g.dom = e.d2 and g.id = e.id2
  where b.has_org = 0 and b.is_culture = 1
    and not (g.dom = 21 and exists (select 1 from bcm b2 where b2.id = g.id and b2.has_org = 1))
  union
  select 'O' || g.id::text, g.person_id, g.organism, 27, g.id, cast(null as bigint)
  from orgrow g
  join ix on ix.person_id = g.person_id
  join edge e on e.d1 = 27 and e.id1 = g.id and e.d2 = 36
  join bsp on bsp.specimen_id = e.id2
  where g.dom = 27
    and (g.vid = ix.ed_visit_id or (g.vid is null and g.d >= ix.index_date))
    and not exists (select 1 from edge e2 join bcm b2 on b2.id = e2.id2 where e2.d1 = 27 and e2.id1 = g.id and e2.d2 = 21)
    and not exists (select 1 from edge e3 join bcm b3 on b3.id = e3.id2 where e3.d1 = 36 and e3.id1 = bsp.specimen_id and e3.d2 = 21 and b3.has_org = 1)
  union
  select 'M' || b.id::text, b.person_id, cast(null as integer), 21, b.id, b.id
  from bcm b
  where b.is_culture = 1 and b.has_org = 0 and b.val in (select concept_id from pos)
    and not exists (select 1 from edge e join orgrow g on g.dom = e.d2 and g.id = e.id2 where e.d1 = 21 and e.id1 = b.id)
    and not exists (select 1 from edge e1 join edge e2 on e2.d1 = e1.d2 and e2.id1 = e1.id2
                    join orgrow g on g.dom = e2.d2 and g.id = e2.id2
                    where e1.d1 = 21 and e1.id1 = b.id)
),
iso as (
  select distinct on (r.isolate_id) r.isolate_id, r.person_id, r.organism_concept_id, r.dom, r.rid, r.pid
  from iso_row r
  order by r.isolate_id, r.pid
),
par_n as (select i.pid, count(*) as n from iso i where i.pid is not null group by i.pid),
spec_iso as (
  select i.isolate_id, e.id2 as sid from iso i join edge e on e.d1 = i.dom and e.id1 = i.rid and e.d2 = 36
  union
  select i.isolate_id, e.id2 from iso i join edge e on e.d1 = 21 and e.id1 = i.pid and e.d2 = 36
),
spec_n as (select si.sid, count(distinct si.isolate_id) as n from spec_iso si group by si.sid),
anc as (
  select i.isolate_id, i.dom, i.rid as id from iso i
  union
  select i.isolate_id, 21, i.pid from iso i join par_n pn on pn.pid = i.pid where pn.n = 1
  union
  select si.isolate_id, 36, si.sid from spec_iso si join spec_n sn on sn.sid = si.sid where sn.n = 1
),
att as (
  select a.isolate_id, a.dom, a.id from anc a where a.dom in (21, 27)
  union
  select a.isolate_id, e.d2, e.id2 from anc a join edge e on e.d1 = a.dom and e.id1 = a.id where e.d2 in (21, 27)
),
mdro_set(concept_id) as (values (45770553),(37017134),(36307673),(1621092),(1988251),(44806682)),
mdro_org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37017134, 45770553)),
entb as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4166716),
mdro_fact as (
  select 27 as dom, o.observation_id as id
  from @cdm.observation o
  where ((o.observation_concept_id in (select concept_id from mdro_set) or o.observation_source_concept_id in (select concept_id from mdro_set))
         and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
         and coalesce(o.value_as_number, 1) <> 0
         and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present'))
     or ((o.value_as_concept_id in (select concept_id from mdro_set) or o.qualifier_concept_id in (select concept_id from mdro_set))
         and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg))
  union
  select 21, m.measurement_id
  from @cdm.measurement m
  where ((m.measurement_concept_id in (select concept_id from mdro_set) or m.measurement_source_concept_id in (select concept_id from mdro_set))
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_set)
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select concept_id from entb) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from att a join mdro_fact f on f.dom = a.dom and f.id = a.id where a.isolate_id = i.isolate_id)
              or i.organism_concept_id in (select concept_id from mdro_org)
            then 1 else 0 end as mdro
from iso i
