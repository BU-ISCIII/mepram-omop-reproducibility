-- s3_81 Site of infection Unknown (item 45 = 12): persons whose site rows (status 32890, S1) all fall outside the sets of the 11 other site rows (one site per patient, rows.csv), whatever concept Unknown received; rows with NULL condition_source_value (empty site loaded with the Unknown concept, S1; empty source values are NULL, G4) are not item 45 = 12 and are not counted
with cls as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4175297, 4028389, 255848, 4028062, 196152, 3655135, 195856, 81902, 195588,
                                   4028265, 441589, 4320030, 201093, 4028070, 435785, 4181811, 1077006, 4326841,
                                   1076394, 4181583, 4044878, 4283893, 4226263, 372328, 4193176, 72410, 4262590,
                                   4193182, 4129391, 433823)
  union
  select 4170143
  union
  select 4258835
),
site as (
  select co.person_id, co.condition_concept_id, co.condition_source_value
  from @cdm.condition_occurrence co
  where co.condition_status_concept_id = 32890
)
select distinct s.person_id
from site s
where s.condition_source_value is not null
  and not exists (select 1
                  from site s2
                  where s2.person_id = s.person_id
                    and s2.condition_concept_id in (select concept_id from cls))
