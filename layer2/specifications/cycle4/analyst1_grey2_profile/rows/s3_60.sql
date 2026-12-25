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
hattr(concept_id) as (values (1340204),(4214956),(4188893),(4215685),(3001062),(4160039),(3035885)),
abx as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 21602795),
dlink as (select case when exists (select 1 from @cdm.drug_exposure d0 where d0.visit_occurrence_id is not null) then 1 else 0 end as linked)
select d.person_id
from @cdm.drug_exposure d join ix on ix.person_id = d.person_id cross join dlink
where (d.drug_concept_id in (select concept_id from abx) or d.drug_source_concept_id in (select concept_id from abx))
  and (ix.index_date is null or d.drug_exposure_start_date <= ix.index_date + 365)
  and (d.drug_exposure_start_date < ix.index_date
       or (d.visit_occurrence_id is not null and d.visit_occurrence_id is distinct from ix.ed_visit_id)
       or (d.visit_occurrence_id is null and dlink.linked = 1))
union
select o.person_id
from @cdm.observation o join ix on ix.person_id = o.person_id
where o.observation_concept_id in (select concept_id from hattr) and o.value_as_concept_id in (select concept_id from abx)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and (ix.index_date is null or o.observation_date <= ix.index_date + 365)
