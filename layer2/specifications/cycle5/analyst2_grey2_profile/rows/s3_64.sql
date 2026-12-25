with neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
sp as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4121349, 4124377, 4179206, 3661484, 4070667, 4145603, 4035421, 4145656, 4063122, 45772272, 4107114, 4102679, 4033677))
select d.person_id from @cdm.device_exposure d where d.device_concept_id not in (select concept_id from sp)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id = 1340204
  and o.value_as_concept_id in (37204303, 37204304, 4169265, 4223622)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
