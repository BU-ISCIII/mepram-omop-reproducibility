with idx as (
  select p.person_id,
         coalesce(ed.d, lv.d, op.d) as index_date
  from @cdm.person p
  left join (select vo.person_id, min(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              where vo.visit_concept_id in (9203, 262)
              group by vo.person_id) ed on ed.person_id = p.person_id
  left join (select vo.person_id, max(vo.visit_start_date) as d
               from @cdm.visit_occurrence vo
              group by vo.person_id) lv on lv.person_id = p.person_id
  left join (select opx.person_id, min(opx.observation_period_start_date) as d
               from @cdm.observation_period opx
              group by opx.person_id) op on op.person_id = p.person_id
),
vis as (
  select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
),
pv as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4175297, 255848, 4238808, 4028062, 196152, 4326255, 3655135, 195856, 81902, 194997,
    4028265, 4119460, 201093, 4320030, 4029043, 435613, 4029803, 133547, 133566, 44810826, 44810827, 44810828,
    44811383, 4028070, 435785, 378143, 40480849, 4181811, 43021283, 42537216, 42537043, 4258835, 4181583, 4044878,
    4208784, 372328, 4283893, 4226263, 4234533, 374655, 4214374, 72410, 4262590, 4308690, 4129391, 199067, 4021397,
    4302765, 4102318, 4063697, 4193988, 4327875, 44790687, 4328373)
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (439727, 194984)
  union
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (201901)
  union
  select concept_id from @cdm.concept where concept_id in (432250, 432545)
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select concept_id from @cdm.concept where concept_id in (4214956)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
left join vis v on v.visit_occurrence_id = co.visit_occurrence_id
where co.condition_concept_id in (select concept_id from pv)
  and (co.condition_start_date < i.index_date
       or v.visit_start_date < i.index_date
       or co.condition_status_concept_id = 32906)
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
left join vis v on v.visit_occurrence_id = o.visit_occurrence_id
where o.observation_concept_id in (select concept_id from pv)
  and (o.observation_date < i.index_date or v.visit_start_date < i.index_date)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
union
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from pv)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
