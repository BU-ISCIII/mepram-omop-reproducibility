with named as (
  select ca.descendant_concept_id as c from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (
    81902,
    4175297, 4028389, 255848,
    4028062, 196152,
    3655135, 195856, 192956,
    201093, 4320030, 435613,
    4181811, 4149606, 1077006, 4326841, 43021261, 43021262, 42537043, 42537216, 42537495, 42537497, 42537540, 764914, 764921, 764924, 37395728, 4201197, 40487398, 763164, 763165,
    4181583, 4044878, 4283893, 4226263, 4234533, 4183452, 374655, 440751, 4214374, 24969,
    4028265, 4119460, 441589,
    72410, 4262590, 141663,
    4028070, 435785,
    4129391, 199067, 436180, 4021397, 4062133, 4102318, 4302765, 4060296, 4034154, 74434, 4063697)
  union select 4170143 union select 4258835 union select 4193988
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id not in (select c from named)
  and co.condition_source_value is not null
