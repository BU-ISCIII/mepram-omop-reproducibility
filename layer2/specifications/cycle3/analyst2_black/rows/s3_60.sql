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
atc as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 21602795
),
ah as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  union
  select v.concept_id from (values (3021806),(3001062)) as v(concept_id)
),
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696))
select de.person_id
from @cdm.drug_exposure de
join idx i on i.person_id = de.person_id
where (de.drug_concept_id in (select concept_id from atc)
       or de.drug_source_concept_id in (select concept_id from atc))
  and de.drug_exposure_start_date <= i.index_date + 365
  and not (coalesce(de.route_concept_id, 0) = 0
           and de.drug_exposure_start_date >= i.index_date
           and (de.drug_exposure_start_date <= i.index_date + 1
                or coalesce(de.visit_occurrence_id = i.ed_visit_id, false)))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from ah)
  and o.value_as_concept_id in (select concept_id from atc)
  and o.observation_date <= i.index_date + 365
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
