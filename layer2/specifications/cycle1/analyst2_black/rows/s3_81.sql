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
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
),
s1 as (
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
),
sp as (
  select co.person_id
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from sall)
    and co.condition_start_date >= i.index_date
  union
  select o.person_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where o.observation_date >= i.index_date
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from sall)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0
          and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
      or (o.value_as_concept_id in (select concept_id from sall)
          and (o.observation_concept_id in (4160001,46234706,46234708,46234711,3027027,4234469,3025141,37158808,4084383)
               or o.observation_source_concept_id = 4084383)))
)
select i.person_id
from idx i
where not exists (select 1 from sp where sp.person_id = i.person_id)
