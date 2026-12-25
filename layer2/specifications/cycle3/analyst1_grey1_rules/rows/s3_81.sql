with unk(concept_id) as (
  values (4327875), (44790687), (432545)
),
oth as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 4220328, 4311853, 195588, 198199,
                                   4175297, 255848, 4028389,
                                   4028062, 196152,
                                   3655135, 195856, 192956, 198809,
                                   4320030, 201093, 4029043, 435613,
                                   4258835, 4149606, 42537043,
                                   4181583, 4044878, 372328, 4283893, 4226263,
                                   4028265, 441589,
                                   4193176, 72410, 4262590, 141663,
                                   4028070, 435785,
                                   4193988, 4129391, 199067, 4021397, 4075295)
    and ca.descendant_concept_id not in (
      select ca2.descendant_concept_id
      from @cdm.concept_ancestor ca2
      where ca2.ancestor_concept_id = 4291005)
  union select 4170143
  union select 1076394
  union select 1077006
  union select 37395591
),
site as (
  select co.person_id, co.condition_concept_id
  from @cdm.condition_occurrence co
  where co.condition_status_concept_id = 32890
),
eu as (
  select distinct site.person_id
  from site
  where site.condition_concept_id in (select concept_id from unk)
),
eo as (
  select distinct site.person_id
  from site
  where site.condition_concept_id in (select concept_id from oth)
)
select eu.person_id
from eu
union
select site.person_id
from site
where not exists (select 1 from eu)
  and not exists (select 1 from eo where eo.person_id = site.person_id)
