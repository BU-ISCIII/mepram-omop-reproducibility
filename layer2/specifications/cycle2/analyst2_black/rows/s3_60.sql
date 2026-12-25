with er as (
  select distinct descendant_concept_id as concept_id
  from @cdm.concept_ancestor
  where ancestor_concept_id in (9203, 262)
),
vis as (
  select vo.person_id, vo.visit_start_date,
         row_number() over (partition by vo.person_id
                            order by case when er.concept_id is null then 1 else 0 end,
                                     vo.visit_start_date, vo.visit_occurrence_id) as rn
  from @cdm.visit_occurrence vo
  left join er on er.concept_id = vo.visit_concept_id
),
ed as (
  select p.person_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join vis v on v.person_id = p.person_id and v.rn = 1
  left join (select person_id, min(observation_period_start_date) as op_start
             from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
edv as (
  select vo.visit_occurrence_id
  from @cdm.visit_occurrence vo
  join ed on ed.person_id = vo.person_id
  where vo.visit_start_date >= ed.index_date
),
abx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 21602795
),
dx as (
  select de.person_id, de.drug_exposure_start_date as d, de.visit_occurrence_id as vid
  from @cdm.drug_exposure de
  where de.drug_concept_id in (select concept_id from abx)
     or de.drug_source_concept_id in (select concept_id from abx)
),
edx as (
  select distinct dx.person_id
  from dx
  where dx.vid in (select visit_occurrence_id from edv)
)
select dx.person_id
from dx
join ed on ed.person_id = dx.person_id
where dx.d <= ed.index_date + 365
  and (dx.d < ed.index_date
       or (dx.vid is not null and dx.vid not in (select visit_occurrence_id from edv))
       or (dx.vid is null and dx.person_id in (select person_id from edx)))
union
select o.person_id
from @cdm.observation o
join ed on ed.person_id = o.person_id
where o.value_as_concept_id in (select concept_id from abx)
  and o.observation_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                   where ancestor_concept_id = 1340204)
  and o.observation_date <= ed.index_date + 365
