with
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470)),
car as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
  union
  select v.c from (values (36684426),(36684433),(37174492),(37174493)) v(c)
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4259632
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37017134, 45770553)
),
cr as (
  select o.observation_id as id, o.person_id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car) or o.observation_source_concept_id in (select concept_id from car)
),
orgrow as (
  select 21 as dom, m.measurement_id as id
  from @cdm.measurement m
  where m.value_as_concept_id in (select concept_id from org)
  union all
  select 27, o.observation_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from org) and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg))
     or o.value_as_concept_id in (select concept_id from org)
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
)
select distinct cr.person_id
from cr join edge e on e.d1 = 27 and e.id1 = cr.id
        join orgrow g on g.dom = e.d2 and g.id = e.id2
