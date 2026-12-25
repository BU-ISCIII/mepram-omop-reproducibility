with er as (
  select v.person_id, v.visit_occurrence_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
     or v.visit_concept_id in (9203, 262)
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from er e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                   where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
epv as (
  select e.visit_occurrence_id from er e
  union
  select v.visit_occurrence_id
  from @cdm.visit_occurrence v
  join idx i on i.person_id = v.person_id
  where v.visit_start_date >= i.index_date
),
uk as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (44790687, 4327875)
  union select unnest(array[44790687, 4327875, 432250])
),
allsite as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (
    81902,                                                   -- urinary
    4175297, 255848,                                         -- pulmonary
    4028062, 196152, 201901,                                 -- intra-abdominal
    3655135, 195856, 192956,                                 -- biliary
    4320030, 201093, 435613, 4299470,                        -- skin and soft tissue
    4258835, 43021283, 4181811, 42537043, 42537216,
    763164, 763165, 1076394, 37395591,                       -- venous catheter (and other vascular devices)
    4044878, 4181583, 4283893, 4226263, 4234533, 372328,
    374655, 440751, 4214374,                                 -- ENT
    4028265, 4119460,                                        -- cardiovascular
    4193176, 72410, 141663, 4262590, 4180167, 4308690,       -- osteoarticular
    4028070, 435785, 378143,                                 -- central nervous system
    4193182, 4129391, 199067, 4102318, 436180, 4021397,
    4302765, 4239651, 45768620)                              -- obstetrics-gynaecological
  union select unnest(array[81902, 4175297, 255848, 4028062, 196152, 201901, 3655135, 195856, 192956,
                            4320030, 201093, 435613, 4299470, 4181811, 42537043, 42537216, 763164, 763165,
                            1076394, 37395591, 4044878, 4181583, 4283893, 4226263, 4234533, 372328, 374655,
                            440751, 4214374, 4028265, 4119460, 4193176, 72410, 141663, 4262590, 4180167,
                            4308690, 4028070, 435785, 378143, 4193182, 4129391, 199067, 4102318, 436180,
                            4021397, 4302765, 4239651, 45768620])
  except
  select x.descendant_concept_id from @cdm.concept_ancestor x
  where x.ancestor_concept_id in (4291005, 439727)
),
att as (
  select unnest(array[3027027, 4234469, 46234711, 4160001, 46234706, 46234710, 37158808]) as concept_id
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 45878583, 4132135, 45884086, 9190, 45880296, 4124462,
                      45878582, 45878588, 4272339, 45880729, 4129922, 45877986, 4301433, 45878559]) as concept_id
),
siteper as (
  select c.person_id
  from @cdm.condition_occurrence c
  join idx i on i.person_id = c.person_id
  where c.condition_concept_id in (select concept_id from allsite)
    and (c.visit_occurrence_id is null or c.visit_occurrence_id in (select visit_occurrence_id from epv))
    and c.condition_start_date >= i.index_date - 1
  union
  select o.person_id
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where (o.observation_concept_id in (select concept_id from allsite)
         or (o.observation_concept_id in (select concept_id from att)
             and o.value_as_concept_id in (select concept_id from allsite)))
    and (o.visit_occurrence_id is null or o.visit_occurrence_id in (select visit_occurrence_id from epv))
    and o.observation_date >= i.index_date - 1
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
)
select c.person_id
from @cdm.condition_occurrence c
join idx i on i.person_id = c.person_id
where c.condition_concept_id in (select concept_id from uk)
  and (c.visit_occurrence_id is null or c.visit_occurrence_id in (select visit_occurrence_id from epv))
  and c.condition_start_date >= i.index_date - 1
union
select o.person_id
from @cdm.observation o
join idx i on i.person_id = o.person_id
where (o.observation_concept_id in (select concept_id from uk)
       or (o.observation_concept_id in (select concept_id from att)
           and o.value_as_concept_id in (select concept_id from uk)))
  and (o.visit_occurrence_id is null or o.visit_occurrence_id in (select visit_occurrence_id from epv))
  and o.observation_date >= i.index_date - 1
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0', 'no', 'n', 'false', 'negative', 'absent', 'none', 'unknown', 'not present', 'not detected')
union
select p.person_id
from @cdm.person p
where p.person_id not in (select s.person_id from siteper s)
