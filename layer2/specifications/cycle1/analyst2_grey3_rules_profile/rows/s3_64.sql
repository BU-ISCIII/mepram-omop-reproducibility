with spec as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4121349, 4124377, 4219637, 4070667, 4063122, 4107114, 4102679)
),
spsrc as (
  select unnest(array[3558697, 4231223, 4234785, 3556122, 3556123, 4208026, 3564680, 764927,
                      4234631, 3555913, 3558950, 3586481, 3558896, 35225434, 3558892, 3558910,
                      35225415, 45542495]) as concept_id
),
gen as (
  select unnest(array[4169265, 4223622, 4205702, 4306146, 4139147, 45767987, 4280677, 4060422]) as concept_id
),
src as (
  select unnest(array[4265443, 35225431, 45547380]) as concept_id
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select de.person_id
from @cdm.device_exposure de
where de.device_concept_id not in (select concept_id from spec)
  and coalesce(de.device_source_concept_id, 0) not in (select concept_id from spsrc)
union
select po.person_id
from @cdm.procedure_occurrence po
where po.procedure_concept_id = 37204303
   or po.procedure_source_concept_id in (select concept_id from src)
union
select co.person_id
from @cdm.condition_occurrence co
where co.condition_source_concept_id in (select concept_id from src)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and (((o.observation_concept_id in (select concept_id from gen)
         or o.observation_source_concept_id in (select concept_id from src))
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
    or (o.value_as_concept_id in (37204303, 37204304)
        and o.observation_concept_id in (1340204, 4214956, 4215685, 3001062, 40770405))
    or (o.value_as_concept_id in (select concept_id from gen)
        and (o.observation_concept_id between 1340204 and 1340226
             or o.observation_concept_id in (4214956,4215685,3001062,40770405,4160001,4160039,
                                             46234706,46234708,46234711))))
