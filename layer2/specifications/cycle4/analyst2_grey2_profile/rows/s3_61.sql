with inf as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (432250, 255848, 4175297, 4028062, 196152, 4195847, 3655135, 195856,
    192956, 81902, 4028265, 4119460, 201093, 4320030, 435613, 4029043, 443600, 4028070, 435785,
    4147498, 4181811, 4149606, 42537216, 42537043, 1077006, 4326841, 43021262, 4044878, 4181583,
    257011, 4226263, 4283893, 372328, 72410, 4262590, 141663, 80482, 4129391, 4193988, 4200518,
    199067, 4328373, 37016308)
  union
  select 4170143
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (194984, 439727, 4267414, 132736, 4202922, 132797, 196236)
)
select distinct co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from inf)
  and co.visit_occurrence_id is null
  and coalesce(co.condition_status_concept_id, 0) <> 32890
