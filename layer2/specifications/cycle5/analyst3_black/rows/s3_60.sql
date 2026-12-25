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
abx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 21602795
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (21601245, 21601278)
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select concept_id from @cdm.concept where concept_id in (4214956, 4215685)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
)
select d.person_id
from @cdm.drug_exposure d
join idx i on i.person_id = d.person_id
left join @cdm.visit_occurrence v on v.visit_occurrence_id = d.visit_occurrence_id
where (d.drug_concept_id in (select concept_id from abx)
       or d.drug_source_concept_id in (select concept_id from abx))
  and d.drug_exposure_start_date <= i.index_date + 365
  and (d.drug_exposure_start_date < i.index_date
       or v.visit_start_date < i.index_date
       or coalesce(d.route_concept_id, 0) <> 0)
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.value_as_concept_id in (select concept_id from abx)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and o.observation_date <= i.index_date + 365
