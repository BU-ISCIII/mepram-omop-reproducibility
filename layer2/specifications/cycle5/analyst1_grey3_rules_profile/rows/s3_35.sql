/* s3_35 Immunosuppression (item 29 Yes), revised: desc(4242843 Immunosuppression), Template C. H2, H3: item 29 is
   1340204 + 4242843 (Yes, 948) or 40481925 + 4242843 (No, 2907), together 3855 (achilles 822). The roots 433740,
   4157007 and 4153516 are dropped: item 30 (causes) writes 4239314 Primary immune deficiency disorder under the same
   attribute, and it descends from 433740 (E3, E7, E11). */
with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4242843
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
