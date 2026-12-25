with ed_vc as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (9203, 262)
  union select 9203
  union select 262
),
v as (
  select vo.person_id, vo.visit_occurrence_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when e.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join ed_vc e on e.concept_id = vo.visit_concept_id
),
op as (
  select op1.person_id, min(op1.observation_period_start_date) as op_start
  from @cdm.observation_period op1
  group by op1.person_id
),
ix as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join v on v.person_id = p.person_id and v.rn = 1
  left join op on op.person_id = p.person_id
),
inf as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373)
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id in (439727, 4291005, 132797, 196236))
),
mdr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 37017134
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
    and ca.descendant_concept_id not in (select concept_id from mdr)
),
pos(concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438), (4188539), (45877994)
),
pinf as (
  select co.person_id, co.condition_occurrence_id
  from @cdm.condition_occurrence co
  join ix on ix.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and coalesce(co.condition_status_concept_id, 0) <> 32890
    and co.condition_start_date < ix.index_date
),
fr2 as (
  select fr.fact_id_1 as cond_id, fr.fact_id_2 as obs_id
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 19 and fr.domain_concept_id_2 = 27
  union
  select fr.fact_id_2, fr.fact_id_1
  from @cdm.fact_relationship fr
  where fr.domain_concept_id_1 = 27 and fr.domain_concept_id_2 = 19
),
porg as (
  select p.person_id, o.observation_id
  from pinf p
  join fr2 on fr2.cond_id = p.condition_occurrence_id
  join @cdm.observation o on o.observation_id = fr2.obs_id and o.person_id = p.person_id
  where o.observation_concept_id in (select concept_id from org)
)
select distinct po.person_id
from porg po
join @cdm.observation f
  on f.observation_event_id = po.observation_id
 and f.obs_event_field_concept_id in (1147165, 1147762)
 and f.person_id = po.person_id
where f.observation_concept_id in (select concept_id from mdr)
  and f.value_as_concept_id in (select concept_id from pos)
