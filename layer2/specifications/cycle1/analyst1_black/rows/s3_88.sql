-- s3_88 Site of infection Osteoarticular (item 45 = 10): 4193176 Musculoskeletal infective disorder, 72410 Infection of bone, 4262590 Infective arthritis + desc, minus desc of the skin and soft tissue set (4320030, 201093); index episode (G2, G4, G5)
with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4193176, 72410, 4262590)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4320030, 201093)
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
)
select co.person_id
from @cdm.condition_occurrence co
join idx i on i.person_id = co.person_id
left join @cdm.visit_occurrence v on v.visit_occurrence_id = co.visit_occurrence_id
where co.condition_concept_id in (select concept_id from cs)
  and ((v.visit_occurrence_id is not null and v.visit_start_date >= i.index_date
        and co.condition_start_date >= i.index_date)
       or (v.visit_occurrence_id is null and co.condition_start_date = i.index_date))
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
left join @cdm.visit_occurrence v on v.visit_occurrence_id = o.visit_occurrence_id
where o.observation_concept_id in (select concept_id from cs)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and ((v.visit_occurrence_id is not null and v.visit_start_date >= i.index_date
        and o.observation_date >= i.index_date)
       or (v.visit_occurrence_id is null and o.observation_date = i.index_date))
