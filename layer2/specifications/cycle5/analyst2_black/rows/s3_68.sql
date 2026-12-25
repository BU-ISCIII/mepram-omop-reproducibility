with neg(concept_id) as (values (4188540),(45878245),(4132135),(45884086),(9189),(45878583),(9190),(45880296),(4253629),(45878588),(4272339),(45880729),(4124462),(45878582),(4125556),(40480940),(4032324),(4030249),(4139623),(4129922),(45877986),(4301433),(45878559),(4294169),(45882470)),
h as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204),
ps as (select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (37204304, 40481840, 4033677)
  except select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4145884, 4160418, 4102679))
select p.person_id from @cdm.procedure_occurrence p where p.procedure_concept_id in (select concept_id from ps)
union
select d.person_id from @cdm.device_exposure d where d.device_concept_id in (select concept_id from ps)
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from ps)
  and not (o.observation_concept_id = 1340204 and o.value_as_concept_id = 37204304)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
