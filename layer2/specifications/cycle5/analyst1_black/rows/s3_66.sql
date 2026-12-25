/* s3_66 MDRO previous infection (items 74, 79): previous-infection record (condition, observation, history-of value; infection set as s3_61) dated strictly before the index date that is itself an MDR infection, desc(37016308, 4249827), or is linked within 3 hops (FACT_RELATIONSHIP, *_event_id, EPISODE_EVENT; never through visits or person) to a positive MDRO flag, an MDR organism or a resistance phenotype (E8, G10, G11) */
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
nores as (
  select concept_id from neg
  union select unnest(array[4038110, 36210475, 4307105, 45884178, 4043352, 45881795, 1472220])
),
mdr as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37017134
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
phen as (
  select unnest(array[3009403, 3025242, 3024831, 3009016, 3004705, 3023852, 3014271, 3035366, 3022324,
                      3025361, 3027141, 3006072, 3024521, 3023143, 3009196, 43533627, 43533628]) as concept_id
),
fr as (
  select case f.domain_concept_id_1 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t1,
         f.fact_id_1::bigint as id1,
         case f.domain_concept_id_2 when 21 then 'measurement' when 27 then 'observation' when 36 then 'specimen'
           when 19 then 'condition_occurrence' when 10 then 'procedure_occurrence' when 17 then 'device_exposure'
           when 13 then 'drug_exposure' else 'other' end as t2,
         f.fact_id_2::bigint as id2
  from @cdm.fact_relationship f
),
evl as (
  select 'measurement'::text as t1, m.measurement_id::bigint as id1,
         split_part(c.concept_name, '.', 1) as t2, m.measurement_event_id::bigint as id2
  from @cdm.measurement m join @cdm.concept c on c.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union all
  select 'observation', o.observation_id::bigint, split_part(c.concept_name, '.', 1), o.observation_event_id::bigint
  from @cdm.observation o join @cdm.concept c on c.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union all
  select split_part(c.concept_name, '.', 1), ee.event_id::bigint, 'episode', ee.episode_id::bigint
  from @cdm.episode_event ee join @cdm.concept c on c.concept_id = ee.episode_event_field_concept_id
),
lk as (
  select t1, id1, t2, id2 from fr
  union select t2, id2, t1, id1 from fr
  union select t1, id1, t2, id2 from evl
  union select t2, id2, t1, id1 from evl
),
node as (
  select 'measurement'::text as t, m.measurement_id::bigint as id, m.measurement_concept_id as c,
         m.value_as_concept_id as val, m.value_as_number::numeric as num
  from @cdm.measurement m
  union all
  select 'observation', o.observation_id::bigint, o.observation_concept_id, o.value_as_concept_id,
         o.value_as_number::numeric
  from @cdm.observation o
),
r0 as (
  select 'condition_occurrence'::text as t, co.condition_occurrence_id::bigint as id, co.person_id,
         co.condition_concept_id as c
  from @cdm.condition_occurrence co
  join idx i on i.person_id = co.person_id
  where co.condition_concept_id in (select concept_id from inf)
    and co.condition_start_date < i.index_date
  union all
  select 'observation', o.observation_id::bigint, o.person_id,
         case when o.observation_concept_id in (1340204, 4214956) then o.value_as_concept_id
              else o.observation_concept_id end
  from @cdm.observation o
  join idx i on i.person_id = o.person_id
  where o.observation_date < i.index_date
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from inf)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0)
      or (o.observation_concept_id in (1340204, 4214956)
          and o.value_as_concept_id in (select concept_id from inf)))
),
h1 as (
  select r.person_id, r.t as rt, r.id as rid, l.t2 as t, l.id2 as id
  from r0 r join lk l on l.t1 = r.t and l.id1 = r.id
  where l.t2 not in ('other', 'person') and l.t2 not like 'visit%'
),
h2 as (
  select h.person_id, h.rt, h.rid, l.t2 as t, l.id2 as id
  from h1 h join lk l on l.t1 = h.t and l.id1 = h.id
  where l.t2 not in ('other', 'person') and l.t2 not like 'visit%'
    and not (l.t2 = h.rt and l.id2 = h.rid)
),
h3 as (
  select h.person_id, h.rt, h.rid, l.t2 as t, l.id2 as id
  from h2 h join lk l on l.t1 = h.t and l.id1 = h.id
  where l.t2 not in ('other', 'person') and l.t2 not like 'visit%'
    and not (l.t2 = h.rt and l.id2 = h.rid)
),
flagged as (
  select x.person_id
  from (select person_id, t, id from h1
        union select person_id, t, id from h2
        union select person_id, t, id from h3) x
  join node n on n.t = x.t and n.id = x.id
  where (n.c in (37017134, 4249826, 1988251, 21491103, 3032808, 3034634, 3035240, 37016308, 4249827)
         and coalesce(n.val, 0) not in (select concept_id from nores)
         and coalesce(n.num, 1) <> 0)
     or n.val in (select concept_id from mdr)
     or n.val in (36307673, 1621092)
     or (n.c in (select concept_id from phen) and coalesce(n.val, 0) not in (select concept_id from nores))
)
select r.person_id from r0 r where r.c in (select concept_id from mdrinf)
union
select f.person_id from flagged f
