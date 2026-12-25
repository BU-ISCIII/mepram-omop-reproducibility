with sa (site, pri, anc) as (
  values (1, 10, 4175297), (1, 10, 255848), (1, 10, 4028389), (1, 10, 4307774), (1, 10, 4170143),
         (2, 11, 4028062), (2, 11, 196152),
         (3, 1, 3655135), (3, 1, 4231827), (3, 1, 195856),
         (4, 2, 81902),
         (5, 5, 4028265), (5, 5, 4119460), (5, 5, 441589),
         (6, 6, 4320030), (6, 6, 201093), (6, 6, 4029043), (6, 6, 435613),
         (7, 4, 4028070), (7, 4, 435785),
         (8, 3, 4181811), (8, 3, 4258835), (8, 3, 1077006), (8, 3, 4326841), (8, 3, 42537216), (8, 3, 42537043),
         (8, 3, 4149606), (8, 3, 1076394),
         (9, 8, 4181583), (9, 8, 4044878), (9, 8, 4226263), (9, 8, 4283893), (9, 8, 372328),
         (10, 7, 4193176), (10, 7, 72410), (10, 7, 4262590), (10, 7, 141663),
         (11, 9, 4193988), (11, 9, 4193182), (11, 9, 4129391), (11, 9, 433823), (11, 9, 762465), (11, 9, 199067)
),
sr as (
  select co.person_id, co.condition_concept_id as cid
  from @cdm.condition_occurrence co
  where co.condition_status_concept_id = 32890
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
  select sr.person_id, coalesce(rs.site, 12) as site,
         row_number() over (partition by sr.person_id order by coalesce(rs.pri, 12)) as rn
  from sr
  left join rs on rs.person_id = sr.person_id and rs.cid = sr.cid and rs.rn = 1
)
select distinct person_id
from ps
where rn = 1 and site = 10
