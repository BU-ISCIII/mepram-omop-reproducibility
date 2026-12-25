with
ix as (
  select p.person_id, v.visit_occurrence_id as ed_visit_id, coalesce(v.visit_start_date, op.op_start) as index_date
  from @cdm.person p
  left join lateral (
    select vo.visit_occurrence_id, vo.visit_start_date from @cdm.visit_occurrence vo
    where vo.person_id = p.person_id
    order by case when vo.visit_concept_id in (9203, 262)
                    or vo.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))
                  then 0 else 1 end, vo.visit_start_date, vo.visit_occurrence_id
    limit 1) v on true
  left join (select person_id, min(observation_period_start_date) as op_start from @cdm.observation_period group by person_id) op on op.person_id = p.person_id
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470)),
attr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360),(1340204),(4214956),(4188893),(4215685),(3001062),(4160039),(3035885)),
h(concept_id) as (values (8715),(3019044),(4150408)),
m12(concept_id) as (values (765460),(45876704),(45883457),(45884501),(1620668),(45883617),(45879055)),
m1(concept_id) as (values (4274816),(764622)),
hrec as (
  select o.person_id, o.observation_date as d, o.qualifier_concept_id as q, o.value_as_concept_id as val
  from @cdm.observation o
  where (o.observation_concept_id in (select concept_id from h) or o.observation_source_concept_id in (select concept_id from h))
    and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
    and coalesce(o.value_as_number, 1) <> 0
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present')
  union all
  select o.person_id, o.observation_date, o.qualifier_concept_id, cast(null as integer)
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from attr) and o.value_as_concept_id in (select concept_id from h)
    and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  union all
  select pr.person_id, pr.procedure_date, pr.modifier_concept_id, cast(null as integer)
  from @cdm.procedure_occurrence pr
  where pr.procedure_concept_id in (select concept_id from h) or pr.procedure_source_concept_id in (select concept_id from h)
),
hm as (
  select r.person_id,
         case when coalesce(r.q, 0) in (select concept_id from m12) or coalesce(r.val, 0) in (select concept_id from m12) then 12
              when coalesce(r.q, 0) in (select concept_id from m1) or coalesce(r.val, 0) in (select concept_id from m1) then 1
              when r.d between ix.index_date - 366 and ix.index_date - 32 then 12
              when r.d between ix.index_date - 31 and ix.index_date - 1 then 1
              else 0 end as mark
  from hrec r join ix on ix.person_id = r.person_id
),
hp as (
  select hm.person_id, count(*) as n,
         sum(case when hm.mark = 12 then 1 else 0 end) as n12,
         sum(case when hm.mark = 1 then 1 else 0 end) as n1,
         sum(case when hm.mark = 0 then 1 else 0 end) as n0
  from hm group by hm.person_id
)
select hp.person_id from hp where hp.n1 > 0 or (hp.n >= 2 and hp.n12 < hp.n)
