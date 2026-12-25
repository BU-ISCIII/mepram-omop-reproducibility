/* s3_81 Site Unknown (item 45 = 12). Same as s3_79 (R6, S1): site row outside sites 1-11 (an empty site is loaded as Unknown, S1), or no site row at all */
with
sm0 as (
  select ca.descendant_concept_id as concept_id, s.site, s.pri
  from (values (4181811,8,1),(42537216,8,1),(4149606,8,1),(1076394,8,1),(763165,8,1),
               (3655135,3,2),(195856,3,2),(192956,3,2),(44805136,3,2),(81902,4,3),(198199,4,3),(195588,4,3),(36715430,4,3),
               (4193988,11,4),(4129391,11,4),(4193182,11,4),(199067,11,4),(4102318,11,4),(4021397,11,4),(4302765,11,4),
               (4028069,7,5),(4028070,7,5),(435785,7,5),(378143,7,5),
               (72410,10,6),(141663,10,6),(4262590,10,6),(4308690,10,6),(4120327,10,6),
               (4044878,9,7),(372328,9,7),(4283893,9,7),(4226263,9,7),(4181583,9,7),(4234533,9,7),(374655,9,7),(4214374,9,7),(24969,9,7),
               (4175297,1,8),(255848,1,8),(4028389,1,8),(4238808,1,8),
               (4028265,5,9),(4119460,5,9),(4194154,5,9),(4121631,5,9),(4235812,5,9),
               (201093,6,10),(4320030,6,10),(435613,6,10),(133566,6,10),
               (4028062,2,11),(196152,2,11),(440448,2,11),(4141224,2,11)) as s(anc, site, pri)
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = s.anc
  union all select 4258835, 8, 1
  union all select 4170143, 1, 8
),
sm as (select distinct on (concept_id) concept_id, site, pri from sm0 order by concept_id, pri),
sr as (
  select co.person_id, co.condition_occurrence_id as id, coalesce(sm.site, 12) as site, coalesce(sm.pri, 99) as pri
  from @cdm.condition_occurrence co
  left join sm on sm.concept_id = co.condition_concept_id
  where co.condition_status_concept_id = 32890
),
ed as (select distinct on (person_id) person_id, site from sr order by person_id, pri, id)
select ed.person_id from ed where ed.site = 12
union
select p.person_id
from @cdm.person p
where not exists (select 1 from ed where ed.person_id = p.person_id)
  and exists (select 1 from ed)
