with dev as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4102679
),
prc as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4145884, 42538119)
),
src as (
  select unnest(array[3558892, 3558910, 35225415, 45542495]) as concept_id
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from dev)
   or de.device_source_concept_id in (select concept_id from src)
union
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from prc)
   or po.procedure_source_concept_id in (select concept_id from src)
union
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from prc)
   or co.condition_source_concept_id in (select concept_id from src)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and (((o.observation_concept_id in (select concept_id from dev)
         or o.observation_concept_id in (select concept_id from prc)
         or o.observation_source_concept_id in (select concept_id from src))
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
    or ((o.value_as_concept_id in (select concept_id from dev)
         or o.value_as_concept_id in (select concept_id from prc))
        and (o.observation_concept_id between 1340204 and 1340226
             or o.observation_concept_id in (4214956,4215685,3001062,40770405,4160001,4160039,
                                             46234706,46234708,46234711))))
