with idx as (
  select p.person_id,
         coalesce(v.visit_start_date, op.d) as index_date,
         v.visit_occurrence_id as ed_visit_id
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date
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
ah as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select v.concept_id from (values (3001062)) as v(concept_id)
),
ac(concept_id) as (values (3027027),(4234469),(46234706),(46234708),(46234710),(46234711),(4206460),(37158808),(4303401)),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696))
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from ah)
  and o.value_as_concept_id in (select concept_id from inf)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
union
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
where co.condition_concept_id in (select concept_id from inf)
  and (co.condition_status_concept_id = 32906
       or not (coalesce(co.visit_occurrence_id = i.ed_visit_id and co.condition_start_date >= i.index_date - 1, false)
               or coalesce(co.visit_occurrence_id is null
                           and co.condition_start_date between i.index_date and i.index_date + 1, false)))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from inf)
       or (o.observation_concept_id in (select concept_id from ac)
           and o.value_as_concept_id in (select concept_id from inf)))
  and not (coalesce(o.visit_occurrence_id = i.ed_visit_id and o.observation_date >= i.index_date - 1, false)
           or coalesce(o.visit_occurrence_id is null
                       and o.observation_date between i.index_date and i.index_date + 1, false))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
