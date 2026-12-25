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
hs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (8715, 4205408, 4214577)
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4138933)
),
att as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340216
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 9189, 45878583, 4132135, 45884086, 4253629, 9190, 45880296, 45878588,
    4124462, 45878582, 4272339, 45880729, 763692, 45876662, 4139623, 42530718, 4032324, 4030249, 40481925,
    4129922, 45877986, 4301433, 45878559)
),
dob as (
  select o.person_id, o.observation_date, lower(coalesce(o.observation_source_value, '')) as sv
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from hs) or o.observation_concept_id = 3019044)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'unknown', 'none', 'not detected', 'no growth')
)
select o.person_id from @cdm.observation o
where o.value_as_concept_id in (select concept_id from hs)
  and o.observation_concept_id in (select concept_id from att)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select b.person_id from dob b
join idx i on i.person_id = b.person_id
where b.observation_date between i.index_date - 31 and i.index_date - 1
union
select b.person_id from dob b
where b.sv similar to '%(month|mes|1m|30d|30 d)%'
  and b.sv not similar to '%(12|year|año)%'
union
select vo.person_id from @cdm.visit_occurrence vo
join idx i on i.person_id = vo.person_id
where vo.visit_concept_id in (9201, 262, 32037, 32760)
  and vo.visit_start_date between i.index_date - 31 and i.index_date - 1
