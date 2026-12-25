with vis as (
  select distinct on (v.person_id) v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
ed as (
  select p.person_id, coalesce(vis.visit_start_date, op.d) as index_date, vis.visit_occurrence_id
  from @cdm.person p
  left join vis on vis.person_id = p.person_id
  left join (select person_id, min(observation_period_start_date) as d
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),
  (4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),
  (4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
fld as (
  select concept_id, upper(left(concept_name, 1)) as d
  from @cdm.concept
  where vocabulary_id = 'CDM'
    and concept_name in ('measurement.measurement_id', 'observation.observation_id', 'specimen.specimen_id')
),
e0 as (
  select 'M'::text as d1, m.measurement_id::bigint as id1, f.d as d2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  union all
  select 'O', o.observation_id::bigint, f.d, o.observation_event_id::bigint
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  union all
  select case fr.domain_concept_id_1 when 21 then 'M' when 27 then 'O' else 'S' end, fr.fact_id_1::bigint,
         case fr.domain_concept_id_2 when 21 then 'M' when 27 then 'O' else 'S' end, fr.fact_id_2::bigint
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (21, 27, 36) and fr.domain_concept_id_2 in (21, 27, 36)
  union all
  select f.d, ee.event_id::bigint, 'E', ee.episode_id::bigint
  from @cdm.episode_event ee join fld f on f.concept_id = ee.episode_event_field_concept_id
),
lnk as (select d1, id1, d2, id2 from e0 union select d2, id2, d1, id1 from e0),
bspec as (
  select s.specimen_id::bigint as id from @cdm.specimen s
  where s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
bctx0 as (
  select m.measurement_id::bigint as id from @cdm.measurement m
  where m.measurement_concept_id in (3023368, 3005745, 3006673, 3027095, 3017348, 3017879, 3004730,
                                     3007827, 3027759, 3024543, 3049876, 3053320, 3009171, 1470017, 1469621)
  union
  select l.id1 from lnk l join bspec b on b.id = l.id2 where l.d1 = 'M' and l.d2 = 'S'
),
bctx as (
  select id from bctx0
  union
  select l.id1 from lnk l join bctx0 b on b.id = l.id2 where l.d1 = 'M' and l.d2 = 'M'
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select concept_id from @cdm.concept where concept_id in (45770553, 37017134)
),
mdro_cs(concept_id) as (values (45770553),(37017134),(1988251),(21491103),(36307673),(1621092),(37154632)),
ph(code, anc) as (values (1, 37042456),(1, 37074113),(1, 37052798),(2, 37060998),(2, 37025855),(2, 37037161),
  (3, 37042923),(4, 37038447),(5, 37055082),(6, 37050543),(6, 37030670),(7, 37022081),(8, 37061061),
  (9, 37048138),(10, 37070099),(11, 37071989),(12, 37075895)),
phc as (
  select ph.code, ca.descendant_concept_id as concept_id
  from ph join @cdm.concept_ancestor ca on ca.ancestor_concept_id = ph.anc
),
res as (
  select m.measurement_id::bigint as id, m.person_id, m.measurement_date as dt, m.value_as_concept_id as v
  from @cdm.measurement m
  join ed on ed.person_id = m.person_id
  where m.measurement_id in (select id from bctx)
    and (m.value_as_concept_id in (select concept_id from org)
         or m.value_as_concept_id in (9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508))
    and m.measurement_concept_id not in (1988251, 21491103, 3032808, 3034634, 3035240, 3038950, 40766210,
                                         45770553, 37017134, 37154632)
    and m.measurement_concept_id not in (select concept_id from phc)
    and (m.visit_occurrence_id = ed.visit_occurrence_id or m.measurement_date >= ed.index_date)
),
iso_o as (select id, person_id, dt, v from res where v in (select concept_id from org)),
iso_p as (
  select r.id, r.person_id,
    coalesce((select min(o.value_as_concept_id) from lnk a
              join @cdm.observation o on o.observation_id = a.id2
              where a.d1 = 'M' and a.id1 = r.id and a.d2 = 'O'
                and o.value_as_concept_id in (select concept_id from org)), 0) as v
  from res r
  where r.v not in (select concept_id from org)
    and not exists (select 1 from lnk a join iso_o i on i.id = a.id2
                    where a.d1 = 'M' and a.id1 = r.id and a.d2 = 'M')
    and not exists (select 1 from lnk a join lnk b on b.d2 = a.d2 and b.id2 = a.id2
                    join iso_o i on i.id = b.id1
                    where a.d1 = 'M' and a.id1 = r.id and a.d2 in ('S', 'E') and b.d1 = 'M')
    and not exists (select 1 from iso_o i where i.person_id = r.person_id and i.dt = r.dt)
),
iso as (select id, person_id, v from iso_o union all select id, person_id, v from iso_p),
orgm as (
  select m.measurement_id::bigint as id from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
),
anc as (
  select i.id as iso_id, 'M'::text as d, i.id as aid from iso i
  union
  select i.id, a.d2, a.id2
  from iso i join lnk a on a.d1 = 'M' and a.id1 = i.id
  where (a.d2 = 'M' and a.id2 not in (select id from orgm))
     or (a.d2 in ('S', 'E')
         and (select count(*) from lnk g join orgm x on x.id = g.id2
              where g.d1 = a.d2 and g.id1 = a.id2 and g.d2 = 'M') = 1)
),
ev as (
  select 'M'::text as d, m.measurement_id::bigint as id from @cdm.measurement m
  where (m.measurement_concept_id in (select concept_id from mdro_cs)
         and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg)
         and m.value_as_number is distinct from 0)
     or m.value_as_concept_id in (select concept_id from mdro_cs)
  union all
  select 'O', o.observation_id::bigint from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from mdro_cs)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and o.value_as_number is distinct from 0)
      or o.value_as_concept_id in (select concept_id from mdro_cs))
),
phe as (
  select 'M'::text as d, m.measurement_id::bigint as id, phc.code
  from @cdm.measurement m join phc on phc.concept_id = m.measurement_concept_id
  where coalesce(m.value_as_concept_id, 0) in (0, 4148441, 45878594, 9191, 45884084, 4181412, 4188539, 45877994, 45877985)
  union all
  select 'O', o.observation_id::bigint, phc.code
  from @cdm.observation o join phc on phc.concept_id = o.observation_concept_id
  where coalesce(o.value_as_concept_id, 0) in (0, 4148441, 45878594, 9191, 45884084, 4181412, 4188539, 45877994, 45877985)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
ent as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716)
select i.id as isolate_id,
  i.person_id,
  i.v as organism_concept_id,
  case
    when i.v = 4011683 then 'Escherichia coli'
    when i.v = 4209452 then 'Klebsiella pneumoniae'
    when i.v = 4149419 then 'Staphylococcus aureus'
    when i.v = 4198675 then 'Pseudomonas aeruginosa'
    when i.v = 4321152 then 'Streptococcus pneumoniae'
    when i.v in (select concept_id from ent) then 'Other Enterobacterales'
    else 'Other bacteria'
  end as aetiology,
  case when exists (select 1 from anc a join lnk l on l.d2 = a.d and l.id2 = a.aid
                    join ev on ev.d = l.d1 and ev.id = l.id1
                    where a.iso_id = i.id)
         or exists (select 1 from anc a join lnk l on l.d2 = a.d and l.id2 = a.aid
                    join phe on phe.d = l.d1 and phe.id = l.id1
                    where a.iso_id = i.id)
       then 1 else 0 end as mdro
from iso i
