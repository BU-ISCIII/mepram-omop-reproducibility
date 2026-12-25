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
pinf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135, 4029043, 4181811, 4193176, 4028265, 4193988, 4028070, 4327875, 4328373)
),
pi as (
  select co.condition_occurrence_id as id, co.person_id
  from @cdm.condition_occurrence co join ix on ix.person_id = co.person_id
  where (co.condition_concept_id in (select concept_id from pinf) or co.condition_source_concept_id in (select concept_id from pinf))
    and (co.visit_occurrence_id is null or co.visit_occurrence_id is distinct from ix.ed_visit_id)
    and co.condition_status_concept_id is distinct from 32890
    and co.condition_start_date < ix.index_date
),
mdro_set(concept_id) as (values (45770553),(37017134),(36307673),(1621092),(1988251),(44806682)),
me as (
  select o.observation_id as id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from mdro_set) or o.observation_source_concept_id in (select concept_id from mdro_set))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present')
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
select pi.person_id
from pi join edge e1 on e1.d1 = 19 and e1.id1 = pi.id
        join me on e1.d2 = 27 and e1.id2 = me.id
union
select pi.person_id
from pi join edge e1 on e1.d1 = 19 and e1.id1 = pi.id
        join edge e2 on e2.d1 = e1.d2 and e2.id1 = e1.id2
        join me on e2.d2 = 27 and e2.id2 = me.id
