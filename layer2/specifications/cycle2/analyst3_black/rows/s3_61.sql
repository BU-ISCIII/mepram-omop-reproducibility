with idx as (
  select p.person_id, coalesce(e.d, a.d, op.d) as index_date, coalesce(e.vid, a.vid) as index_visit_id
  from @cdm.person p
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                                          where ca.ancestor_concept_id in (9203, 262))
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) e on e.person_id = p.person_id
  left join (select distinct on (v.person_id) v.person_id, v.visit_start_date as d, v.visit_occurrence_id as vid
             from @cdm.visit_occurrence v
             order by v.person_id, v.visit_start_date, v.visit_occurrence_id) a on a.person_id = p.person_id
  left join (select op1.person_id, min(op1.observation_period_start_date) as d
             from @cdm.observation_period op1 group by op1.person_id) op on op.person_id = p.person_id
),
inf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 4181583,
                                   81902, 192964, 198199, 195588, 4311853,
                                   4028389, 4175297, 255848, 4173813,
                                   4028062, 196152, 3655135, 195856, 192956,
                                   201093, 4320030, 435613, 4029043, 4028864,
                                   4181811, 4149606, 4326841, 4258835,
                                   4044878, 4283893, 372328, 4226263, 4234533,
                                   4028265, 4134889, 4119460,
                                   72410, 4180167, 4262590, 141663,
                                   4028070, 4029499, 435785,
                                   4193988, 4129391, 199067, 4200518)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 132797, 196236, 132736, 4280828)
),
hist as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 1340204
  union
  select c.concept_id from @cdm.concept c where c.concept_id = 4214956
),
neg as (
  select c.concept_id from @cdm.concept c
  where c.concept_id in (4188540, 45878245, 4132135, 45884086, 9189, 45878583, 9190, 45880296, 4124462, 45878582, 4272339,
                         45880729, 45878588, 4253629, 4032324, 4139623, 42530718, 4142856, 36307742, 763692, 4129922)
     or (c.domain_id in ('Meas Value', 'Observation') and c.concept_class_id in ('Answer', 'Qualifier Value')
         and lower(c.concept_name) in ('no', 'negative', 'absent', 'not detected', 'none', 'false', 'not present',
                                       'no growth', 'not isolated', 'unknown', 'never', 'known absent'))
)
select co.person_id
from @cdm.condition_occurrence co
join idx on idx.person_id = co.person_id
where co.condition_concept_id in (select concept_id from inf)
  and (co.condition_start_date < idx.index_date
       or (co.condition_start_date > idx.index_date and co.visit_occurrence_id is distinct from idx.index_visit_id))
union
select o.person_id
from @cdm.observation o
join idx on idx.person_id = o.person_id
where o.observation_concept_id in (select concept_id from inf)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(coalesce(o.value_as_string, '')) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none')
  and (o.observation_date < idx.index_date
       or (o.observation_date > idx.index_date and o.visit_occurrence_id is distinct from idx.index_visit_id))
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from hist)
  and o.value_as_concept_id in (select concept_id from inf)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
