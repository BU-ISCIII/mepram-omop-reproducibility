/* s3_66 MDRO previous infection (items 74, 79): previous-infection record (infection set as s3_61) that is not an ED-episode record (condition or observation without a visit, or with a visit or date before the index; or a history-of value) and that is itself an MDR infection, desc(37016308, 4249827), or is linked through FACT_RELATIONSHIP to an organism OBSERVATION (desc 4259632) carrying a positive MDRO flag: a Multidrug-resistant bacteria OBSERVATION (desc 37017134) whose observation_event_id points to the organism (obs_event_field_concept_id 1147165) with a positive value. Revised: ext03 shows previous-infection conditions (no visit, no status, ext05) linked to organism observations by 44818768 Has causative agent, and ext02 shows every organism observation with its own 37017134 flag (E. coli 1032 + 1098 = 2130), so the 3-hop search, the phenotype and MDR-organism branches and the strict date-before-index rule of spec_start are replaced by this explicit chain (E7, E8, E10) */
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
pos as (select unnest(array[9191, 45884084, 4126681, 4188539, 45877994, 4181412]) as concept_id),
mdr as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37017134
  union select 37017134
),
org as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632 and ca.descendant_concept_id not in (37017134, 4249826)
),
mdrinf as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (37016308, 4249827)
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
r0 as (
  select 19 as dom, co.condition_occurrence_id::bigint as id, co.person_id, co.condition_concept_id as c
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = co.visit_occurrence_id
  where co.condition_concept_id in (select concept_id from inf)
    and (co.visit_occurrence_id is null or vo.visit_start_date < i.index_date
         or co.condition_start_date < i.index_date)
  union all
  select 27, o.observation_id::bigint, o.person_id,
         case when o.observation_concept_id in (1340204, 4214956) then o.value_as_concept_id
              else o.observation_concept_id end
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  left join @cdm.visit_occurrence vo on vo.visit_occurrence_id = o.visit_occurrence_id
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from inf)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0
          and (o.visit_occurrence_id is null or vo.visit_start_date < i.index_date
               or o.observation_date < i.index_date))
      or (o.observation_concept_id in (1340204, 4214956)
          and o.value_as_concept_id in (select concept_id from inf)))
),
orgl as (
  select r.person_id, o.observation_id::bigint as oid
  from r0 r
  join @cdm.fact_relationship f on f.domain_concept_id_1 = r.dom and f.fact_id_1 = r.id
                               and f.domain_concept_id_2 = 27
  join @cdm.observation o on o.observation_id = f.fact_id_2 and o.person_id = r.person_id
  where o.observation_concept_id in (select concept_id from org)
)
select r.person_id from r0 r where r.c in (select concept_id from mdrinf)
union
select l.person_id
from orgl l
where exists (select 1 from @cdm.observation fl
              where fl.observation_event_id = l.oid
                and fl.obs_event_field_concept_id = 1147165
                and fl.person_id = l.person_id
                and fl.observation_concept_id in (select concept_id from mdr)
                and fl.value_as_concept_id in (select concept_id from pos))
