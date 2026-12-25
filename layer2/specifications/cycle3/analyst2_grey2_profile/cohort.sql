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
neg(concept_id) as (values (4188540),(45878245),(9189),(45878583),(9190),(45880296),(4132135),(45884086),(4124462),(4272339),(4139623),(36309869),(4253629),(45878588),(40480940),(4157699),(4129922),(45877986),(45876636),(4301433),(45878559),(4069590),(45884153),(4084764),(4217851),(45884696)),
ac(concept_id) as (values (3027027),(4234469),(46234706),(46234708),(46234710),(46234711),(4206460),(37158808),(4303401)),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  union select 132797
),
sepsis_p as (
  select co.person_id
  from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from sep)
         or (o.observation_concept_id in (select concept_id from ac)
             and o.value_as_concept_id in (select concept_id from sep)))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','unknown','desconocido','not present')
),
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
bcr as (
  select m.person_id, m.value_as_concept_id,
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
  select b.person_id
  from bcr b
  where b.value_as_concept_id in (select concept_id from org)
     or b.value_as_concept_id in (9191, 45884084, 4126681, 45877985, 4181412, 45879438, 4188539, 45877994)
     or b.vs in ('positive', 'positivo', 'pos', 'yes', 'si', '1')
)
select i.person_id,
       i.index_date::date as index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcp b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
