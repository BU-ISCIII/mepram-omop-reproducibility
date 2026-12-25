select co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (4028062, 196152, 201901)
    except
    select descendant_concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (4175297, 4028389, 255848, 3655135, 195856, 192956,
                                  81902, 4311853, 198199, 195588, 4028265, 4119460, 441589,
                                  4320030, 201093, 435613, 4029043, 4028070, 435785,
                                  4181583, 4044878, 4226263, 4283893, 372328,
                                  72410, 141663, 4180167, 4262590,
                                  4129391, 4193988, 4060296, 199067, 4102318, 4200518, 4302765, 4021397,
                                  4291005))
