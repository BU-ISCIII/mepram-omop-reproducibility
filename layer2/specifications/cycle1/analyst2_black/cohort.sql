with idx as (
  select p.person_id,
         coalesce(
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id and v.visit_concept_id in (9203, 262)),
           (select min(v.visit_start_date) from @cdm.visit_occurrence v
             where v.person_id = p.person_id),
           (select min(op.observation_period_start_date) from @cdm.observation_period op
             where op.person_id = p.person_id)) as index_date
  from @cdm.person p
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
),
pos as (
  select unnest(array[9191,45884084,4126681,45877985,4181412,45879438,4188539,45877994,
                      4135944,45879152,4186921,42530751,36032835]) as concept_id
),
sep as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 132797
  except
  select descendant_concept_id from @cdm.concept_ancestor where ancestor_concept_id in (196236, 4102318)
),
sepsis_p as (
  select co.person_id from @cdm.condition_occurrence co
  where co.condition_concept_id in (select concept_id from sep)
  union
  select o.person_id from @cdm.observation o
  where coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and ((o.observation_concept_id in (select concept_id from sep)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0
          and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown'))
      or (o.value_as_concept_id in (select concept_id from sep)
          and o.observation_concept_id in (4160001,46234706,46234708,46234711,3027027,4234469,3025141,37158808)))
),
org as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4259632
),
flagorg as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 4249826
),
bctest as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1092812, 1092738, 4107893)
),
culttest as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (1092812, 1092738, 4107893, 4189544, 37046498,
                                3002619, 3024461, 3013867, 3042936, 3033740)
),
bspec as (
  select s.specimen_id from @cdm.specimen s
  where s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
fld as (
  select c.concept_id,
         case split_part(lower(c.concept_name), '.', 1)
           when 'measurement' then 21 when 'observation' then 27 when 'specimen' then 36
           when 'condition_occurrence' then 19 when 'procedure_occurrence' then 10
           when 'device_exposure' then 17 when 'drug_exposure' then 13 end as dom
  from @cdm.concept c
  where c.vocabulary_id = 'CDM' and c.concept_class_id = 'Field'
),
lnk as (
  select fr.domain_concept_id_1 as d1, fr.fact_id_1 as i1, fr.domain_concept_id_2 as d2, fr.fact_id_2 as i2
  from @cdm.fact_relationship fr
  union
  select fr.domain_concept_id_2, fr.fact_id_2, fr.domain_concept_id_1, fr.fact_id_1
  from @cdm.fact_relationship fr
  union
  select 21, m.measurement_id, f.dom, m.measurement_event_id
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select f.dom, m.measurement_event_id, 21, m.measurement_id
  from @cdm.measurement m join fld f on f.concept_id = m.meas_event_field_concept_id
  where m.measurement_event_id is not null
  union
  select 27, o.observation_id, f.dom, o.observation_event_id
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
  union
  select f.dom, o.observation_event_id, 27, o.observation_id
  from @cdm.observation o join fld f on f.concept_id = o.obs_event_field_concept_id
  where o.observation_event_id is not null
),
bcm as (
  select m.measurement_id, m.person_id, m.value_as_concept_id as v,
         case when m.measurement_concept_id in (select concept_id from culttest) then 1 else 0 end as is_cult
  from @cdm.measurement m
  join idx i on i.person_id = m.person_id
  where m.measurement_date >= i.index_date - 1
    and (m.measurement_concept_id in (select concept_id from bctest)
         or ((m.measurement_concept_id in (select concept_id from culttest)
              or m.value_as_concept_id in (select concept_id from org))
             and exists (select 1 from lnk l join bspec s on s.specimen_id = l.i2
                         where l.d1 = 21 and l.i1 = m.measurement_id and l.d2 = 36)))
),
bcpos as (
  select b.person_id from bcm b
  where (b.v in (select concept_id from pos) and b.is_cult = 1)
     or (b.v in (select concept_id from org)
         and (b.v not in (select concept_id from flagorg) or b.is_cult = 1))
  union
  select o.person_id from @cdm.observation o
  join idx i on i.person_id = o.person_id
  join lnk l on l.d1 = 27 and l.i1 = o.observation_id and l.d2 = 36
  join bspec s on s.specimen_id = l.i2
  where o.observation_date >= i.index_date - 1
    and ((o.value_as_concept_id in (select concept_id from org)
          and o.value_as_concept_id not in (select concept_id from flagorg))
      or (o.observation_concept_id in (select concept_id from org)
          and o.observation_concept_id not in (select concept_id from flagorg)
          and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
          and coalesce(o.value_as_number, 1) <> 0))
)
select i.person_id,
       i.index_date,
       case when exists (select 1 from sepsis_p s where s.person_id = i.person_id) then 1 else 0 end as sepsis,
       case when exists (select 1 from bcpos b where b.person_id = i.person_id) then 1 else 0 end as bc_positive
from idx i
