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
pr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1242869
  union
  select 40481840
  union
  select concept_id from @cdm.concept
  where domain_id = 'Procedure' and standard_concept = 'S'
    and lower(concept_name) like '%prosthe%' and lower(concept_name) not like '%valve%'
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4145119, 4165384)
),
sx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4301351
  except
  select concept_id from pr
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4004517, 4155973, 4300185, 4120445, 37154552, 4322471, 4188466, 4145119, 4165384,
                                4214115, 4322380, 4257824, 4250000, 4227418, 4032243, 4120120, 4324124)
  except
  select unnest(array[37204304, 40492327])
),
hat as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340206
),
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
)
select o.person_id
from @cdm.observation o
where o.value_as_concept_id in (select concept_id from sx)
  and o.observation_concept_id in (select concept_id from hat)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from sx)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
union
select po.person_id
from @cdm.procedure_occurrence po
join ed on ed.person_id = po.person_id
where po.procedure_concept_id in (select concept_id from sx)
  and po.procedure_date between ed.index_date - 365 and ed.index_date
  and (po.procedure_date < ed.index_date
       or po.visit_occurrence_id is null
       or po.visit_occurrence_id not in (select visit_occurrence_id from edv))
