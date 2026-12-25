with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)
         ) as index_date
  from @cdm.person p
),
ev as (
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v
  join idx on idx.person_id = v.person_id
  where v.visit_start_date >= idx.index_date
),
lk as (
  select exists (select 1 from @cdm.condition_occurrence where visit_occurrence_id is not null) as clink,
         exists (select 1 from @cdm.observation where visit_occurrence_id is not null) as olink
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4028265, 4119460)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (43021283, 4181811, 42537216, 42537043, 4149606, 4258835)
),
neg as (
  select concept_id from @cdm.concept
  where concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 36309158, 4124462,
                       45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4294169, 45882470, 4139623)
)
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from cs)
  and c.condition_start_date >= i.index_date
  and (c.visit_occurrence_id in (select visit_occurrence_id from ev)
       or (c.visit_occurrence_id is null and not (select clink from lk)))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and not (coalesce(o.value_as_concept_id, 0) = 0 and coalesce(o.value_as_number, 1) = 0)
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative', 'none')
  and o.observation_date >= i.index_date
  and (o.visit_occurrence_id in (select visit_occurrence_id from ev)
       or (o.visit_occurrence_id is null and not (select olink from lk)))
