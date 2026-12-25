with ed as (
  select distinct on (v.person_id) v.person_id, v.visit_occurrence_id, v.visit_start_date as index_date
  from @cdm.visit_occurrence v
  order by v.person_id,
    case when v.visit_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                     where ancestor_concept_id in (9203, 262)) then 0 else 1 end,
    v.visit_start_date, v.visit_occurrence_id
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
  except
  select x from (values (45770553), (37017134)) v(x)
),
pinf as (
  select co.condition_occurrence_id::bigint as cid, co.person_id
  from @cdm.condition_occurrence co
  join ed on ed.person_id = co.person_id
  where co.condition_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                    where ancestor_concept_id in (4181583, 4175297, 4311853, 4220328, 4028062, 3655135,
                                                                  4029043, 4181811, 4193176, 4028265, 4193988, 4028070,
                                                                  4327875, 4328373))
    and co.visit_occurrence_id is distinct from ed.visit_occurrence_id
    and co.condition_status_concept_id is distinct from 32890
    and co.condition_start_date < ed.index_date
),
fr as (
  select f.fact_id_1::bigint as cid, f.fact_id_2::bigint as oid
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 19 and f.domain_concept_id_2 = 27
    and f.relationship_concept_id in (44818768, 44818866)
  union
  select f.fact_id_2::bigint, f.fact_id_1::bigint
  from @cdm.fact_relationship f
  where f.domain_concept_id_1 = 27 and f.domain_concept_id_2 = 19
    and f.relationship_concept_id in (44818768, 44818866)
)
select distinct p.person_id
from pinf p
join fr on fr.cid = p.cid
join @cdm.observation o on o.observation_id = fr.oid and o.person_id = p.person_id
join @cdm.observation x on x.observation_event_id = o.observation_id
                       and x.obs_event_field_concept_id in (1147165, 1147762)
                       and x.person_id = p.person_id
where (o.observation_concept_id in (select concept_id from org) or o.observation_concept_id = 0)
  and x.observation_concept_id in (37017134, 45770553)
  and x.value_as_concept_id in (9191, 45884084, 4181412, 45877985, 4188539, 45877994, 4123508)
