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
ent as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id = 4166716
),
bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  where m.measurement_concept_id in (select concept_id from bct)
    and m.value_as_concept_id in (select concept_id from pos)
),
bco as (
  select b.measurement_id, b.person_id, o.observation_id,
         o.observation_concept_id as organism_concept_id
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
         x.organism_concept_id,
         27 as anchor_domain,
         cast(x.observation_id as bigint) as anchor_id
  from bco x
  union all
  select 'm' || cast(b.measurement_id as varchar),
         b.person_id,
         cast(null as integer),
         21,
         cast(b.measurement_id as bigint)
  from bc b
  where not exists (select 1 from bco x where x.measurement_id = b.measurement_id)
),
flag as (
  select case when f.obs_event_field_concept_id in (1147165, 1147762) then 27 else 21 end as d,
         cast(f.observation_event_id as bigint) as id
  from @cdm.observation f
  where f.observation_concept_id in (select concept_id from mdr)
    and f.value_as_concept_id in (select concept_id from pos)
    and f.observation_event_id is not null
    and f.obs_event_field_concept_id in (1147165, 1147762, 1147138, 1147729)
)
select i.isolate_id,
       i.person_id,
       i.organism_concept_id,
       case when i.organism_concept_id = 4011683 then 'Escherichia coli'
            when i.organism_concept_id = 4209452 then 'Klebsiella pneumoniae'
            when i.organism_concept_id = 4149419 then 'Staphylococcus aureus'
            when i.organism_concept_id = 4198675 then 'Pseudomonas aeruginosa'
            when i.organism_concept_id = 4321152 then 'Streptococcus pneumoniae'
            when i.organism_concept_id in (select concept_id from ent) then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from flag f
                         where f.d = i.anchor_domain and f.id = i.anchor_id) then 1 else 0 end as mdro
from iso i
