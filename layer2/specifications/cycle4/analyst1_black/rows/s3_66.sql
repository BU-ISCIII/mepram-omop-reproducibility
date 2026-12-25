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
cattr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360)),
hattr(concept_id) as (values (1340204),(4214956),(4188893),(4215685),(3001062),(4160039),(3035885)),
inf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4170143, 4181583, 4175297, 4028389, 255848, 4028062, 196152, 3655135, 195856, 192956, 81902, 4028265, 4119460, 441589, 201093, 4320030, 435613, 4028070, 435785, 4258835, 72410, 4262590, 141663, 4129391, 4193988, 4044878, 4328373)
  union
  select v.c from (values (432250)) v(c)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (132797, 439727, 4267414, 4291005)
),
mdro_set(concept_id) as (values (45770553),(37017134),(36307673),(1621092),(1988251),(44806682)),
mdro_org as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37017134, 45770553)),
mi as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (44806682, 761972, 40486500)),
car as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
  union
  select v.c from (values (36684426),(36684433),(37174492),(37174493)) v(c)
),
pi as (
  select 19 as dom, co.condition_occurrence_id as id, co.person_id
  from @cdm.condition_occurrence co join ix on ix.person_id = co.person_id
  where (co.condition_concept_id in (select concept_id from inf) or co.condition_source_concept_id in (select concept_id from inf))
    and co.condition_start_date < ix.index_date
  union
  select 27, o.observation_id, o.person_id
  from @cdm.observation o join ix on ix.person_id = o.person_id
  where o.observation_date < ix.index_date
    and (
      ((o.observation_concept_id in (select concept_id from inf) or o.observation_source_concept_id in (select concept_id from inf))
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present'))
      or ((o.observation_concept_id in (select concept_id from cattr) or o.observation_concept_id in (select concept_id from hattr))
        and o.value_as_concept_id in (select concept_id from inf)
        and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)))
),
me as (
  select 27 as dom, o.observation_id as id, o.person_id, o.observation_date as d
  from @cdm.observation o
  where (
      (o.observation_concept_id in (select concept_id from mdro_set) or o.observation_source_concept_id in (select concept_id from mdro_set))
      and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.value_as_number, 1) <> 0
      and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present'))
    or (
      (o.value_as_concept_id in (select concept_id from mdro_set) or o.value_as_concept_id in (select concept_id from mdro_org)
        or o.qualifier_concept_id in (select concept_id from mdro_set))
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg))
  union
  select 21, m.measurement_id, m.person_id, m.measurement_date
  from @cdm.measurement m
  where ((m.measurement_concept_id in (select concept_id from mdro_set) or m.measurement_source_concept_id in (select concept_id from mdro_set))
          and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg) and coalesce(m.value_as_number, 1) <> 0)
     or m.value_as_concept_id in (select concept_id from mdro_set)
     or m.value_as_concept_id in (select concept_id from mdro_org)
  union
  select 19, co.condition_occurrence_id, co.person_id, co.condition_start_date
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from mi) or co.condition_source_concept_id in (select concept_id from mi)
),
cr as (
  select 27 as dom, o.observation_id as id
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from car) or o.observation_source_concept_id in (select concept_id from car)
     or o.value_as_concept_id in (select concept_id from car)
  union
  select 19, co.condition_occurrence_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from car) or co.condition_source_concept_id in (select concept_id from car)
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
me_reach as (
  select me.dom, me.id, e.d2, e.id2
  from me join edge e on e.d1 = me.dom and e.id1 = me.id
  union
  select me.dom, me.id, e2.d2, e2.id2
  from me join edge e1 on e1.d1 = me.dom and e1.id1 = me.id
          join edge e2 on e2.d1 = e1.d2 and e2.id1 = e1.id2
)
select me.person_id
from me join me_reach r on r.dom = me.dom and r.id = me.id
        join pi on pi.dom = r.d2 and pi.id = r.id2
union
select me.person_id
from me join pi on pi.dom = me.dom and pi.id = me.id
union
select co.person_id
from @cdm.condition_occurrence co join ix on ix.person_id = co.person_id
where (co.condition_concept_id in (select concept_id from mi) or co.condition_source_concept_id in (select concept_id from mi))
  and co.condition_start_date < ix.index_date
union
select o.person_id
from @cdm.observation o join ix on ix.person_id = o.person_id
where o.observation_date < ix.index_date
  and (
    ((o.observation_concept_id in (select concept_id from mi) or o.observation_source_concept_id in (select concept_id from mi))
      and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.value_as_number, 1) <> 0
      and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present'))
    or ((o.observation_concept_id in (select concept_id from cattr) or o.observation_concept_id in (select concept_id from hattr))
      and o.value_as_concept_id in (select concept_id from mi)
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)))
union
select me.person_id
from me join ix on ix.person_id = me.person_id
where me.d < ix.index_date
  and not exists (select 1 from cr where cr.dom = me.dom and cr.id = me.id)
  and not exists (select 1 from me_reach r join cr on cr.dom = r.d2 and cr.id = r.id2 where r.dom = me.dom and r.id = me.id)
  and exists (select 1 from pi where pi.person_id = me.person_id)
