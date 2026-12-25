/* s3_81 Site of infection Unknown (item 45 = 12): ED-episode site resolved to Unknown (desc 4328373 Pyrexia of unknown origin; exact 432250 Infectious disease, 432545 Bacterial infectious disease, 132736 Bacteremia, 4331670 Infection of bloodstream), or no ED-episode site record at all when the instance holds site records for other persons (G11). Revised: exact 4193176 Musculoskeletal infective disorder added to the shared map as Osteoarticular (ext05: ED admission diagnosis, status 32890, visit-linked, 31 persons; ext04: episode member); spec_start sent these 31 patients to Unknown through the no-site branch, which no longer fires in the instance (the 12 admission-diagnosis concepts of ext05 sum to 3855) (E10) */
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
sm0 as (
  select ca.descendant_concept_id as concept_id, s.site, s.pri
  from (values (4181811, 8, 1), (42537216, 8, 1), (4149606, 8, 1), (1076394, 8, 1), (763165, 8, 1),
               (3655135, 3, 2), (195856, 3, 2), (192956, 3, 2), (44805136, 3, 2),
               (81902, 4, 3), (198199, 4, 3), (195588, 4, 3), (36715430, 4, 3),
               (4193988, 11, 4), (4129391, 11, 4), (4193182, 11, 4), (199067, 11, 4), (4102318, 11, 4),
               (4021397, 11, 4), (4302765, 11, 4),
               (4028070, 7, 5), (435785, 7, 5), (378143, 7, 5),
               (72410, 10, 6), (141663, 10, 6), (4262590, 10, 6), (4308690, 10, 6), (4120327, 10, 6),
               (4044878, 9, 7), (372328, 9, 7), (4283893, 9, 7), (4226263, 9, 7), (4181583, 9, 7),
               (4234533, 9, 7), (374655, 9, 7), (4214374, 9, 7), (24969, 9, 7),
               (4175297, 1, 8), (255848, 1, 8), (4028389, 1, 8), (4238808, 1, 8),
               (4028265, 5, 9), (4119460, 5, 9), (4194154, 5, 9), (4121631, 5, 9), (4235812, 5, 9),
               (201093, 6, 10), (4320030, 6, 10), (435613, 6, 10), (133566, 6, 10),
               (4028062, 2, 11), (196152, 2, 11), (440448, 2, 11), (4141224, 2, 11),
               (4328373, 12, 12)) as s(anc, site, pri)
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = s.anc
  union all
  select x.concept_id, x.site, x.pri
  from (values (4258835, 8, 1), (4170143, 1, 8), (4193176, 10, 6), (432250, 12, 12), (432545, 12, 12),
               (132736, 12, 12), (4331670, 12, 12)) as x(concept_id, site, pri)
),
sm as (select distinct on (sm0.concept_id) sm0.concept_id, sm0.site from sm0 order by sm0.concept_id, sm0.pri),
rec as (
  select co.person_id, co.condition_concept_id as c, co.condition_start_date as d, co.visit_occurrence_id::bigint as v,
         co.condition_status_concept_id as st, 1 as src, co.condition_occurrence_id::bigint as id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sm)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.visit_occurrence_id::bigint,
         null::integer, 2, o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sm)
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and coalesce(lower(trim(o.value_as_string)), '') not in ('0', 'no', 'n', 'false', 'absent', 'negative', 'none')
),
rv as (
  select r.*, i.index_date, vo.visit_start_date as vs
  from rec r
  join idx i on i.person_id = r.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = r.v
),
edl as (
  select distinct rv.person_id from rv where rv.v is not null and rv.vs >= rv.index_date and rv.d >= rv.index_date
),
ed as (
  select distinct on (rv.person_id) rv.person_id, sm.site
  from rv
  join sm on sm.concept_id = rv.c
  where coalesce(rv.st, 0) <> 32906
    and ((rv.v is not null and rv.vs >= rv.index_date and rv.d >= rv.index_date)
         or (rv.v is null and rv.d >= rv.index_date and rv.person_id not in (select person_id from edl)))
  order by rv.person_id, case when rv.st in (32902, 32901, 32890) then 0 else 1 end, rv.d, rv.src, rv.id
)
select ed.person_id from ed where ed.site = 12
union
select p.person_id
from @cdm.person p
where not exists (select 1 from ed where ed.person_id = p.person_id)
  and exists (select 1 from ed)
