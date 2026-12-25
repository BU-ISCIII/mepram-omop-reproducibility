with s as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (81902, 4028389, 255848, 4175297, 4028062, 196152, 3655135, 195856, 192956, 4098128,
                                201093, 4320030, 435613, 4299470, 4181811, 42537216, 1077006, 4181583, 4044878, 4283893,
                                4226263, 4234533, 4028265, 4119460, 72410, 4180167, 4178815, 43021259, 4028070, 4207307,
                                435785, 4193182, 4075295, 4021397, 4302765, 4062133, 199067, 4200518)
  union
  select x from (values (4170143), (4258835), (43021283), (4193176), (4193988)) v(x)
),
site as (
  select co.person_id, co.condition_concept_id as c
  from @cdm.condition_occurrence co
  where co.condition_status_concept_id = 32890
)
select distinct t.person_id
from site t
where t.c not in (select concept_id from s)
  and not exists (select 1 from site k where k.person_id = t.person_id and k.c in (select concept_id from s))
