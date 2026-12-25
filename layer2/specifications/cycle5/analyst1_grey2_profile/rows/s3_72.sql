/* s3_72 Colonisation record dated 0-365 days before the ED date (item 81; item 86 not used, E11): carrier observation, desc(4280828) minus virus carriers, whatever its value, or history-of observation with a carrier value, dated in [index - 365, index] */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
carrier as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4280828
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (44783356, 4015842, 42535080)
)
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from carrier)
       or (o.observation_concept_id in (1340204, 4214956)
           and o.value_as_concept_id in (select concept_id from carrier)))
  and o.observation_date >= i.index_date - 365
  and o.observation_date <= i.index_date
