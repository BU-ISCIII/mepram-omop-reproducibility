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
attr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360),(1340204),(4214956),(4188893),(4215685),(3001062),(4160039),(3035885)),
car as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
  union
  select v.c from (values (36684426),(36684433),(37174492),(37174493)) v(c)
),
org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632),
cr as (
  select 27 as dom, o.observation_id as id, o.person_id, o.observation_date as d,
         case when coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
                and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
                and coalesce(o.value_as_number, 1) <> 0
                and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present')
              then 1 else 0 end as pos
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car) or o.observation_source_concept_id in (select concept_id from car)
  union all
  select 27, o.observation_id, o.person_id, o.observation_date,
         case when coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg) then 1 else 0 end
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from attr) and o.value_as_concept_id in (select concept_id from car)
  union all
  select 19, co.condition_occurrence_id, co.person_id, co.condition_start_date, 1
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car) or co.condition_source_concept_id in (select concept_id from car)
),
orgrow as (
  select 21 as dom, m.measurement_id as id, m.measurement_date as d
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id, o.observation_date
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from org) or o.value_as_concept_id in (select concept_id from org)
),
lnk as (
  select 21 as d1, m.measurement_id as id1,
         case when m.meas_event_field_concept_id in (1147127, 1147663) then 19
              when m.meas_event_field_concept_id in (1147138, 1147729) then 21
              when m.meas_event_field_concept_id in (1147165, 1147762) then 27
              else 36 end as d2,
         m.measurement_event_id as id2
  from @cdm.measurement m
  where m.measurement_event_id is not null
    and m.meas_event_field_concept_id in (1147127, 1147663, 1147138, 1147729, 1147165, 1147762, 1147049, 1147822)
  union all
  select 27, o.observation_id,
         case when o.obs_event_field_concept_id in (1147127, 1147663) then 19
              when o.obs_event_field_concept_id in (1147138, 1147729) then 21
              when o.obs_event_field_concept_id in (1147165, 1147762) then 27
              else 36 end,
         o.observation_event_id
  from @cdm.observation o
  where o.observation_event_id is not null
    and o.obs_event_field_concept_id in (1147127, 1147663, 1147138, 1147729, 1147165, 1147762, 1147049, 1147822)
  union all
  select fr.domain_concept_id_1, fr.fact_id_1, fr.domain_concept_id_2, fr.fact_id_2
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 in (19, 21, 27, 36) and fr.domain_concept_id_2 in (19, 21, 27, 36)
),
edge as (
  select l.d1, l.id1, l.d2, l.id2 from lnk l
  union
  select l.d2, l.id2, l.d1, l.id1 from lnk l
),
cand as (
  select cr.person_id, cr.d as dc, cr.d as dg from cr where cr.pos = 1
  union all
  select cr.person_id, cr.d, g.d
  from cr join edge e1 on e1.d1 = cr.dom and e1.id1 = cr.id
          join orgrow g on g.dom = e1.d2 and g.id = e1.id2
  union all
  select cr.person_id, cr.d, g.d
  from cr join edge e1 on e1.d1 = cr.dom and e1.id1 = cr.id
          join edge e2 on e2.d1 = e1.d2 and e2.id1 = e1.id2
          join orgrow g on g.dom = e2.d2 and g.id = e2.id2
)
select distinct cand.person_id
from cand join ix on ix.person_id = cand.person_id
where cand.dc between ix.index_date - 365 and ix.index_date
   or cand.dg between ix.index_date - 365 and ix.index_date
