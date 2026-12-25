with pos(concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438), (4188539), (45877994)
),
bct as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (3023368, 3005745, 3006673, 3053320, 3049876, 3009171,
                                   1470017, 1469621, 4107893, 1176227)
),
mdr as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 37017134
),
org as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4259632
    and ca.descendant_concept_id not in (select concept_id from mdr)
),
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bct)
    and m.value_as_concept_id in (select concept_id from pos)
),
bco as (
  select b.measurement_id, b.person_id, o.observation_id
  from bc b
  join @cdm.observation o
    on o.observation_event_id = b.measurement_id
   and o.obs_event_field_concept_id in (1147138, 1147729)
   and o.person_id = b.person_id
  where o.observation_concept_id in (select concept_id from org)
),
iso as (
  select 'o' || cast(x.observation_id as varchar) as isolate_id,
         x.person_id,
         27 as anchor_domain,
         cast(x.observation_id as bigint) as anchor_id
  from bco x
  union all
  select 'm' || cast(b.measurement_id as varchar),
         b.person_id,
         21,
         cast(b.measurement_id as bigint)
  from bc b
  where not exists (select 1 from bco x where x.measurement_id = b.measurement_id)
),
ph(phenotype, ancestor_concept_id) as (
  values (1, 37042456), (1, 37062236), (1, 3967595), (1, 40657747), (1, 37074113), (1, 37052798),
         (1, 37025233), (1, 40657990), (1, 37022723), (1, 37074416), (1, 3009403), (1, 3025242),
         (2, 37060998), (2, 37048071), (2, 40657946), (2, 37025855), (2, 37037014), (2, 40657979),
         (2, 37037161), (2, 37056748), (2, 3967398), (2, 40657802), (2, 3009016), (2, 3004705),
         (3, 37042923), (3, 37022718), (3, 40658078), (3, 3014271),
         (4, 37038447), (4, 37064938), (4, 3967504), (4, 1260249), (4, 3035366),
         (5, 37055082), (5, 37076778), (5, 3967555), (5, 3022324),
         (6, 37050543), (6, 37028666), (6, 37024000), (6, 3967472), (6, 40657820), (6, 37030670),
         (6, 37028783), (6, 37071016), (6, 3967634), (6, 40657795), (6, 3025361), (6, 3027141),
         (7, 37022081), (7, 37063367), (7, 37067791), (7, 3967667), (7, 40657783), (7, 3006072),
         (8, 37061061), (8, 37042037), (8, 3967521), (8, 40657813), (8, 3024521),
         (9, 37048138), (9, 37046504), (9, 1260264), (9, 3967436), (9, 40657836), (9, 3023143),
         (10, 37070099), (10, 37052071), (10, 37053769), (10, 3967285), (10, 40657944), (10, 3009196),
         (11, 37071989), (11, 3967502), (11, 43533627),
         (12, 37075895), (12, 3967281), (12, 43533628)
),
phc as (
  select ph.phenotype, ca.descendant_concept_id as concept_id
  from ph
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = ph.ancestor_concept_id
  union
  select ph.phenotype, ph.ancestor_concept_id
  from ph
),
res(concept_id) as (
  values (4148441), (45878594), (1075633)
)
select distinct i.isolate_id, phc.phenotype
from iso i
join @cdm.measurement m
  on cast(m.measurement_event_id as bigint) = i.anchor_id
 and m.person_id = i.person_id
 and ((i.anchor_domain = 27 and m.meas_event_field_concept_id in (1147165, 1147762))
   or (i.anchor_domain = 21 and m.meas_event_field_concept_id in (1147138, 1147729)))
join phc on phc.concept_id = m.measurement_concept_id
where m.value_as_concept_id in (select concept_id from res)
