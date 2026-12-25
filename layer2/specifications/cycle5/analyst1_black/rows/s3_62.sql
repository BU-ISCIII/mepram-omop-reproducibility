/* s3_62 Hospital admission < last month (item 61 Yes): same concepts as s3_59. Counted when a positive record is dated in [index - 31, index), or an inpatient/ICU visit starts in [index - 31, index), or the person has at least 2 distinct positive admission records dated on/after the index (items 60 and 61 both Yes, undated); amends G7 */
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
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
adm as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (8715, 4205408, 4150408)
  union select unnest(array[3019044, 1002132])
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4176269, 4224134, 4197818, 4123930, 4138933)
),
pos as (
  select o.person_id, o.observation_id, o.observation_date as d, i.index_date
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from adm)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0
          and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
      or (o.observation_concept_id in (1340204, 4214956)
          and o.value_as_concept_id in (select concept_id from adm)))
)
select p.person_id
from pos p
where p.d >= p.index_date - 31 and p.d < p.index_date
union
select p.person_id
from pos p
where p.d >= p.index_date
group by p.person_id
having count(distinct p.observation_id) >= 2
union
select v.person_id
from @cdm.visit_occurrence v
join idx i on i.person_id = v.person_id
where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                             where ca.ancestor_concept_id in (9201, 262, 32037))
  and v.visit_start_date >= i.index_date - 31
  and v.visit_start_date < i.index_date
