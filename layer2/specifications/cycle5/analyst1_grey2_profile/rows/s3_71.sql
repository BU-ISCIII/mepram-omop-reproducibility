/* s3_71 ICU admission < last 12 months (item 62 Yes): desc(4138933 Admission to intensive care unit) as a non-negated observation or as the value of 1340218 History of event within 1 year, 1340216 History of event within 1 month or the generic 1340204 / 4214956. Revised: the instance records item 62 as 1340218 + 4138933 (achilles 822: 181; negation 4166732 + 4138933 = 3674; sum 3855); the Intensive Care visit branch is dropped because the instance holds only ER visits (achilles 200/201) (G4, G7 revised; E4, E7) */
with
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
icu as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (4138933)
)
select distinct o.person_id
from @cdm.observation o
where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and ((o.observation_concept_id in (select concept_id from icu)
        and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
        and coalesce(o.value_as_number, 1) <> 0
        and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none'))
    or (o.observation_concept_id in (1340218, 1340216, 1340204, 4214956)
        and o.value_as_concept_id in (select concept_id from icu)))
