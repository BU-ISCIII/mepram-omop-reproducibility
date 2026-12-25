with neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
nx as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (40481925, 4030249, 4032324)),
cs as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4107114, 4188466, 4003037))
select d.person_id from @cdm.device_exposure d where d.device_concept_id in (select concept_id from cs)
union
select p.person_id from @cdm.procedure_occurrence p where p.procedure_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs) and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg) and o.value_as_number is distinct from 0)
    or (o.value_as_concept_id in (select concept_id from cs) and o.observation_concept_id not in (select concept_id from nx))
    or (o.observation_source_concept_id = 3586481 and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)))
