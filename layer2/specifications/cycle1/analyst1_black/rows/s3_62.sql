-- s3_62 Hospital admission < last month (item 61 Yes): concept set of s3_59; a qualifying record dated 1 to 31 days before the index date, or two or more distinct qualifying records (items 60 and 61 both recorded) (G11, E11)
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
  where ca.ancestor_concept_id in (8715, 4205408)
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 3019044
),
neg(concept_id) as (
  values (4188540), (45878245), (4132135), (45884086), (9189), (45878583), (9190), (45880296), (4124462),
         (45878582), (4272339), (4032324), (4030249), (4253629), (4139623), (4129922), (45877986), (4301433)
),
rec as (
  select o.person_id, o.observation_id, o.observation_date as d
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from cs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
  union
  select o.person_id, o.observation_id, o.observation_date
  from @cdm.observation o
  where o.observation_concept_id in (1340204, 40770405)
    and o.value_as_concept_id in (select concept_id from cs)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
)
select r.person_id
from rec r
join idx i on i.person_id = r.person_id
where r.d between i.index_date - 31 and i.index_date - 1
union
select r.person_id
from rec r
group by r.person_id
having count(distinct r.observation_id) >= 2
