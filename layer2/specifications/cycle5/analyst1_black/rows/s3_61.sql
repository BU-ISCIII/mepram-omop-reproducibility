/* s3_61 Previous infection (items 74-75): infection record (condition, observation, history-of value) in the infection set (desc 432250 Infectious disease, all site sets, desc 4328373 Pyrexia of unknown origin; minus HIV, AIDS, viral hepatitis, sepsis, septic shock) classified as previous (G6): history attribute, status 32906 Resolved condition, visit starting before the index or record dated before the index, or no visit while the person's ED infection record is visit-linked. No date restriction otherwise (E11) */
with
ed_visit as (
  select v.visit_occurrence_id, v.person_id, v.visit_start_date
  from @cdm.visit_occurrence v
  where v.visit_concept_id in (9203, 262)
     or v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca
                               where ca.ancestor_concept_id in (9203, 262))
),
idx as (
  select p.person_id,
         coalesce((select min(e.visit_start_date) from ed_visit e where e.person_id = p.person_id),
                  (select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),
                  (select min(op.observation_period_start_date) from @cdm.observation_period op
                    where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540, 45878245, 9189, 9190, 4132135, 4124462, 4139623, 4142856, 4272339,
                      763692, 45876662, 4032324, 4211787, 4301433, 4294169, 4129922, 4069590]) as concept_id
),
inf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (432250, 4328373, 37016308, 4249827, 81902, 198199, 195588, 3655135, 195856, 192956,
                                   4028062, 196152, 440448, 4141224, 4175297, 255848, 4028389, 4238808, 4028265, 4119460,
                                   4194154, 4121631, 4235812, 201093, 4320030, 435613, 133566, 4028070, 435785, 378143,
                                   72410, 141663, 4262590, 4308690, 4120327, 4044878, 372328, 4283893, 4226263, 4181583,
                                   4234533, 374655, 4214374, 24969, 4193988, 4129391, 4193182, 199067, 4302765, 4021397,
                                   4181811, 42537216, 4149606)
  union select unnest(array[4258835, 4170143, 432545, 132736, 4331670])
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4267414, 4291005, 132797, 196236)
),
rec as (
  select co.person_id, co.condition_start_date as d, co.visit_occurrence_id::bigint as v,
         co.condition_status_concept_id as st, 0 as hist
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from inf)
  union all
  select o.person_id, o.observation_date, o.visit_occurrence_id::bigint, null::integer, 0
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from inf)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none')
  union all
  select o.person_id, o.observation_date, o.visit_occurrence_id::bigint, null::integer, 1
  from @cdm.observation o
  where o.observation_concept_id in (1340204, 4214956)
    and o.value_as_concept_id in (select concept_id from inf)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
),
rv as (
  select r.person_id, r.d, r.v, r.st, r.hist, i.index_date, vo.visit_start_date as vs
  from rec r
  join idx i on i.person_id = r.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = r.v
),
edl as (
  select distinct rv.person_id from rv
  where rv.v is not null and rv.vs >= rv.index_date and rv.d >= rv.index_date
)
select rv.person_id
from rv
where rv.hist = 1
   or rv.st = 32906
   or (rv.v is not null and (rv.vs < rv.index_date or rv.d < rv.index_date))
   or (rv.v is null and (rv.d < rv.index_date or rv.person_id in (select person_id from edl)))
