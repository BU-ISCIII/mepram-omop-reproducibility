/* s3_68 Prosthetic surgery < last 12 months (item 64 Yes): procedure/observation 37204304 Implantation procedure (target of 4041259 Implantation of prosthetic device; also E2 source concept) + desc(40481840 Arthroplasty, 1242869 Prosthetic arthroplasty of joint, 4033677 Prosthetic implant) minus heart valve prosthesis and shunts (items 72, 71); generic history-of values exclude 37204304 (assigned to s3_64). Revised: values of 1340218 History of event within 1 year / 1340216 History of event within 1 month are matched against the full set including 37204304, because the instance records item 64 as 1340218 + 37204304 (achilles 822: 278; negation 4166732 + 37204304) and 37204304 occurs under no other attribute (G4 revised; E4) */
with
hs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (40481840, 1242869, 4033677)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4102679, 4107114, 4122288)
),
cs as (select concept_id from hs union select 37204304),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select po.person_id from @cdm.procedure_occurrence po
where po.procedure_concept_id in (select concept_id from cs) or po.procedure_source_concept_id = 4041259
union
select de.person_id from @cdm.device_exposure de where de.device_concept_id in (select concept_id from cs)
union
select co.person_id from @cdm.condition_occurrence co where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340204, 4214956, 4215685)
        and o.value_as_concept_id in (select concept_id from hs))
    or (o.observation_concept_id in (1340218, 1340216)
        and o.value_as_concept_id in (select concept_id from cs)))
