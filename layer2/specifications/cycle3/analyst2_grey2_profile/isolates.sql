with idx as (
  select p.person_id,
         coalesce(v.visit_start_date, op.d) as index_date,
         v.visit_occurrence_id as ed_visit_id
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date
    from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262) then 0 else 1 end,
             vo.visit_start_date, vo.visit_occurrence_id
    limit 1
  ) v on true
  left join lateral (
    select min(op0.observation_period_start_date) as d
    from @cdm.observation_period op0
    where op0.person_id = p.person_id
  ) op on true
),
pos(concept_id) as (values (9191),(45884084),(4126681),(45877985),(4181412),(45879438),(4188539),(45877994)),
bct as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (3023368, 3009171, 3005745, 3006673, 1091433, 4107893, 4016944)
  union select c from (values (3023368),(3009171),(3005745),(3006673),(1091433),(4107893),(4016944)) v(c)
),
gct as (
  select g.concept_id from (
    select descendant_concept_id as concept_id from @cdm.concept_ancestor
    where ancestor_concept_id in (3002619, 3024461, 3013867, 3033740, 3042936, 3000494, 4189544, 4016945)
    union select c from (values (3002619),(3024461),(3013867),(3033740),(3042936),(3000494),(4189544),(4016945)) v(c)
  ) g
  except select concept_id from bct
),
bsp as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4001225
  union select 4001225
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
ent as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4166716
),
mdr as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37017134, 45770553, 37016308, 36307673, 1621092, 21491103, 1988251, 3032808, 3034634, 3035240)
  union select c from (values (37017134),(45770553),(37016308),(36307673),(1621092),(21491103),(1988251),(3032808),(3034634),(3035240)) v(c)
),
bcr as (
  select m.measurement_id::bigint as mid, m.person_id, m.value_as_concept_id,
         lower(trim(coalesce(m.value_source_value, ''))) as vs
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where m.measurement_concept_id in (select concept_id from bct)
     or (m.measurement_concept_id in (select concept_id from gct)
         and (m.measurement_date >= i.index_date - 1 or m.visit_occurrence_id = i.ed_visit_id)
         and m.meas_event_field_concept_id = 1147049
         and exists (
           select 1
           from @cdm.specimen s
           where s.specimen_id = m.measurement_event_id
             and s.person_id = m.person_id
             and s.specimen_concept_id in (select concept_id from bsp)))
),
bcp as (
  select b.mid, b.person_id, b.value_as_concept_id
  from bcr b
  where b.value_as_concept_id in (select concept_id from pos)
     or b.value_as_concept_id in (select concept_id from org)
     or b.vs in ('positive', 'positivo', 'pos', 'yes', 'si', '1')
),
oo as (
  select b.mid, b.person_id, o.observation_id::bigint as oid, o.observation_concept_id as oc
  from bcp b
  join @cdm.observation o
    on o.obs_event_field_concept_id = 1147138
   and o.observation_event_id = b.mid
   and o.person_id = b.person_id
  where o.observation_concept_id in (select concept_id from org)
    and not (o.observation_concept_id in (select concept_id from mdr) and o.value_as_concept_id is not null)
),
mf as (
  select o.mid
  from oo o
  join @cdm.observation f
    on f.obs_event_field_concept_id = 1147165
   and f.observation_event_id = o.oid
   and f.person_id = o.person_id
  where f.observation_concept_id in (select concept_id from mdr)
    and f.value_as_concept_id in (select concept_id from pos)
  union
  select b.mid
  from bcp b
  join @cdm.observation f
    on f.obs_event_field_concept_id = 1147138
   and f.observation_event_id = b.mid
   and f.person_id = b.person_id
  where f.observation_concept_id in (select concept_id from mdr)
    and f.value_as_concept_id in (select concept_id from pos)
),
iso as (
  select b.mid as isolate_id, b.person_id,
         coalesce((select o.oc from oo o where o.mid = b.mid order by o.oid limit 1),
                  case when b.value_as_concept_id in (select concept_id from org) then b.value_as_concept_id end,
                  0) as organism_concept_id
  from bcp b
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
       case when i.isolate_id in (select mid from mf)
              or i.organism_concept_id in (select concept_id from mdr)
            then 1 else 0 end as mdro
from iso i
