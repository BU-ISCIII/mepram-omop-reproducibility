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
neg as (
  select concept_id from @cdm.concept
  where lower(concept_name) in ('no', 'absent', 'negative', 'not detected', 'not present', 'known absent',
                                'none', 'false', 'normal', 'no growth', 'unknown', 'not done', 'not applicable')
),
sa (site, pri, anc) as (
  values (1, 10, 4175297), (1, 10, 255848), (1, 10, 4028389), (1, 10, 4307774), (1, 10, 4170143),
         (2, 11, 4028062), (2, 11, 196152),
         (3, 1, 3655135), (3, 1, 4231827), (3, 1, 195856),
         (4, 2, 81902),
         (5, 5, 4028265), (5, 5, 4119460), (5, 5, 441589),
         (6, 6, 4320030), (6, 6, 201093), (6, 6, 4029043), (6, 6, 435613),
         (7, 4, 4028070), (7, 4, 435785),
         (8, 3, 4181811), (8, 3, 4258835), (8, 3, 1077006), (8, 3, 4326841),
         (9, 8, 4181583), (9, 8, 4044878), (9, 8, 4226263), (9, 8, 4283893), (9, 8, 372328),
         (10, 7, 4193176), (10, 7, 72410), (10, 7, 4262590), (10, 7, 141663),
         (11, 9, 4193988), (11, 9, 4193182), (11, 9, 4129391), (11, 9, 433823), (11, 9, 762465), (11, 9, 199067),
         (12, 12, 432250), (12, 12, 4328373)
),
hx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (439727, 4267414, 194984, 438112, 4280828)
),
sx as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (132797, 196236, 132736, 4331670)
),
scs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  join sa on sa.anc = ca.ancestor_concept_id
  except
  select concept_id from hx
),
srec as (
  select co.person_id, co.condition_concept_id as cid, co.visit_occurrence_id as vid, co.condition_start_date as d
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from scs)
  union all
  select o.person_id, o.observation_concept_id, o.visit_occurrence_id, o.observation_date
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from scs)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(coalesce(o.value_as_string, '')) not in ('no', 'n', '0', 'false', 'absent', 'negative')
  union all
  select o.person_id, o.value_as_concept_id, o.visit_occurrence_id, o.observation_date
  from @cdm.observation o
  where o.value_as_concept_id in (select concept_id from scs)
    and o.observation_concept_id in (4160039, 3027027, 4234469, 46234711, 4206460, 46234706,
                                     46234710, 4303401, 37158808, 37158809, 46234707, 3025141)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
ctx as (
  select r.person_id, r.cid,
         case when r.vid in (select visit_occurrence_id from edv) then 1 else 0 end as lnk
  from srec r
  join ed on ed.person_id = r.person_id
  where r.d >= ed.index_date
    and (r.vid is null or r.vid in (select visit_occurrence_id from edv))
),
sr as (
  select c.person_id, c.cid
  from ctx c
  where c.lnk = 1
     or not exists (select 1 from ctx c2 where c2.person_id = c.person_id and c2.lnk = 1)
),
rs as (
  select sr.person_id, sr.cid, sa.site, sa.pri,
         row_number() over (partition by sr.person_id, sr.cid
                            order by ca.min_levels_of_separation, sa.pri) as rn
  from sr
  join @cdm.concept_ancestor ca on ca.descendant_concept_id = sr.cid
  join sa on sa.anc = ca.ancestor_concept_id
),
ps as (
  select person_id, site,
         row_number() over (partition by person_id order by pri) as rn
  from rs
  where rn = 1
    and not (site = 12 and cid in (select concept_id from sx))
)
select person_id
from ps
where rn = 1 and site = 12
