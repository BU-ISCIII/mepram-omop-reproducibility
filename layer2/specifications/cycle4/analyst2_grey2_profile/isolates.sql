with bspec as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4001225
),
pos (concept_id) as (
  values (9191), (45884084), (4126681), (45877985), (4181412), (45879438), (4188539), (45877994),
         (36032835), (44803518), (4135944), (45879152)
),
mdr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 37018321, 37018324, 37016308, 40761210)
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id = 4259632
  except
  select concept_id from mdr
),
iso as (
  select m.measurement_id::bigint as mid, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id in (select concept_id from bspec)
    and m.value_as_concept_id in (select concept_id from pos)
),
lo as (
  select o.observation_id::bigint as oid, o.observation_event_id::bigint as mid,
         o.observation_concept_id as c
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
),
io as (
  select i.mid, i.person_id, min(g.concept_id) as org_id
  from iso i
  left join lo on lo.mid = i.mid
  left join org g on g.concept_id = lo.c
  group by i.mid, i.person_id
),
mdrf as (
  select lo.mid
  from @cdm.observation x
  join lo on lo.oid = x.observation_event_id
  where x.obs_event_field_concept_id = 1147165
    and x.observation_concept_id in (select concept_id from mdr)
    and x.value_as_concept_id in (select concept_id from pos)
  union
  select x.observation_event_id::bigint
  from @cdm.observation x
  where x.obs_event_field_concept_id = 1147138
    and x.observation_concept_id in (select concept_id from mdr)
    and x.value_as_concept_id in (select concept_id from pos)
)
select 'M' || io.mid::text as isolate_id,
       io.person_id,
       coalesce(io.org_id, 0) as organism_concept_id,
       case when io.org_id = 4011683 then 'Escherichia coli'
            when io.org_id = 4209452 then 'Klebsiella pneumoniae'
            when io.org_id = 4149419 then 'Staphylococcus aureus'
            when io.org_id = 4198675 then 'Pseudomonas aeruginosa'
            when io.org_id = 4321152 then 'Streptococcus pneumoniae'
            when io.org_id in (select descendant_concept_id from @cdm.concept_ancestor
                               where ancestor_concept_id = 4166716)
              then 'Other Enterobacterales'
            else 'Other bacteria' end as aetiology,
       case when exists (select 1 from mdrf f where f.mid = io.mid) then 1 else 0 end as mdro
from io
