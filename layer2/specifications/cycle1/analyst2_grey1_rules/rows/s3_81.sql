with s1 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4175297, 4028389, 255848)
),
s2 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4028062, 196152, 201901)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4175297, 4028389, 255848, 3655135, 195856, 192956,
                                81902, 4311853, 198199, 195588, 4028265, 4119460, 441589,
                                4320030, 201093, 435613, 4029043, 4028070, 435785,
                                4181583, 4044878, 4226263, 4283893, 372328,
                                72410, 141663, 4180167, 4262590,
                                4129391, 4193988, 4060296, 199067, 4102318, 4200518, 4302765, 4021397,
                                4291005)
),
s3 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3655135, 195856, 192956)
),
s4 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (81902, 4311853, 198199, 195588)
),
s5 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4028265, 4119460, 441589)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4258835, 4181811, 4149606, 42537216, 1077006)
),
s6 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4320030, 201093, 435613, 4029043)
),
s7 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4028070, 435785)
),
s8 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4258835, 4181811, 4149606, 42537216, 1077006)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (81902, 4311853, 198199, 195588, 4028070, 435785, 4028062, 196152)
),
s9 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4181583, 4044878, 4226263, 4283893, 372328)
),
s10 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (72410, 141663, 4180167, 4262590)
),
s11 as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4129391, 4193988, 4060296, 199067, 4102318, 4200518, 4302765, 4021397)
),
sall as (
  select concept_id from s1 union select concept_id from s2 union select concept_id from s3
  union select concept_id from s4 union select concept_id from s5 union select concept_id from s6
  union select concept_id from s7 union select concept_id from s8 union select concept_id from s9
  union select concept_id from s10 union select concept_id from s11
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_source_value is not null
  and not exists (select 1 from @cdm.condition_occurrence c2
                  where c2.person_id = co.person_id
                    and c2.condition_status_concept_id = 32890
                    and c2.condition_concept_id in (select concept_id from sall))
