with allsite as (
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
epi as (
  select ee.event_id as condition_occurrence_id
  from @cdm.episode_event ee
  where ee.episode_event_field_concept_id = 1147127
)
select distinct c.person_id
from @cdm.condition_occurrence c
where (c.condition_status_concept_id = 32890
       or c.condition_occurrence_id in (select condition_occurrence_id from epi))
  and c.condition_concept_id not in (select concept_id from allsite)
