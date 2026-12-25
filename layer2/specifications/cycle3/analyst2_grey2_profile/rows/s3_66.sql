with idx as (
  select p.person_id, coalesce(v.visit_start_date, op.d) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 4328373, 196152, 195856)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (132797, 196236, 132736, 4280828, 439727, 4267414, 194984, 4291005,
                                4186898, 4063381, 438112)
),
mdr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 45770553, 37016308, 36307673, 1621092, 21491103, 1988251, 3032808, 3034634, 3035240)
  union select c from (values (37017134),(45770553),(37016308),(36307673),(1621092),(21491103),(1988251),(3032808),(3034634),(3035240)) v(c)
),
pos(concept_id) as (values (9191),(45884084),(4126681),(45877985),(4181412),(45879438),(4188539),(45877994)),
pc as (
  select co.condition_occurrence_id::bigint as cid, co.person_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.visit_occurrence_id is null
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.condition_concept_id in (select concept_id from inf)
    and co.condition_start_date < i.index_date
),
po as (
  select pc.person_id, fr.fact_id_2::bigint as oid
  from pc
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_1 = 19 and fr.domain_concept_id_2 = 27 and fr.fact_id_1 = pc.cid
  union
  select pc.person_id, fr.fact_id_1::bigint
  from pc
  join @cdm.fact_relationship fr
    on fr.domain_concept_id_2 = 19 and fr.domain_concept_id_1 = 27 and fr.fact_id_2 = pc.cid
)
select po.person_id
from po
join @cdm.observation f
  on f.obs_event_field_concept_id = 1147165
 and f.observation_event_id = po.oid
 and f.person_id = po.person_id
where f.observation_concept_id in (select concept_id from mdr)
  and f.value_as_concept_id in (select concept_id from pos)
union
select po.person_id
from po
join @cdm.observation o on o.observation_id = po.oid and o.person_id = po.person_id
where o.observation_concept_id in (select concept_id from mdr)
  and o.value_as_concept_id in (select concept_id from pos)
