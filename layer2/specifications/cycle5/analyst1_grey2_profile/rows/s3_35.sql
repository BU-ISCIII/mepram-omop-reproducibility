/* s3_35 Immunosuppression (item 29 Yes): desc(4242843 Immunosuppression) minus desc(439727 HIV infection, 4267414 AIDS) (item 24). Revised: the instance records item 29 as 1340204 / 40481925 + 4242843 (achilles 822: 948 + 2907 = 3855); 433740 Immunodeficiency disorder, 4157007 and 4153516 are dropped because item-30 causes share the 1340204 attribute and 4239314 Primary immune deficiency disorder lies in desc(433740) (E3, E7) */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4242843)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (439727, 4267414)
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
)
select co.person_id
from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs)
union
select o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from cs)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340204, 4214956)
        and o.value_as_concept_id in (select concept_id from cs)))
