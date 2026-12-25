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
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1340204, 40481925, 4030249, 4032324)
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 196236
),
sepsis as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from sep)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and o.value_as_number is distinct from 0)
      or (o.value_as_concept_id in (select concept_id from sep)
          and o.observation_concept_id not in (select concept_id from hx)))
),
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
bc as (
  select m.person_id
  from @cdm.measurement m
  join ed on ed.person_id = m.person_id
  where m.measurement_id in (select id from bctx)
    and (m.value_as_concept_id in (select concept_id from org)
         or m.value_as_concept_id in (9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508))
    and m.measurement_concept_id not in (1988251, 21491103, 3032808, 3034634, 3035240, 3038950, 40766210,
                                         45770553, 37017134, 37154632)
    and (m.visit_occurrence_id = ed.visit_occurrence_id or m.measurement_date >= ed.index_date)
)
select ed.person_id,
  ed.index_date::date as index_date,
  case when ed.person_id in (select person_id from sepsis) then 1 else 0 end as sepsis,
  case when ed.person_id in (select person_id from bc) then 1 else 0 end as bc_positive
from ed
