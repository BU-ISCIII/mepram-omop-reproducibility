with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
epi as (select v.visit_occurrence_id from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id where v.visit_start_date >= i.index_date),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
attr as (select unnest(array[3019237,37158808,37158809,46234707,46234710,3013360,3025141,4206460,46234711]) as concept_id),
st as (
  select ca.descendant_concept_id as concept_id, s.rk
  from @cdm.concept_ancestor ca
  join (values (4181811,1),(4149606,1),(42537216,1),(42537043,1),(1077006,1),
               (3655135,2),(195856,2),(192956,2),
               (81902,3),(198199,3),(4311853,3),
               (4028070,4),(435785,4),
               (72410,5),(141663,5),(4262590,5),
               (4129391,6),(199067,6),(4060296,6),
               (4181583,7),(4044878,7),(4283893,7),(4226263,7),
               (201093,8),(4320030,8),(435613,8),
               (4175297,9),(255848,9),(4028389,9),
               (4028265,10),(4119460,10),(4134889,10),
               (4028062,11),(196152,11),
               (4327875,12),(44790687,12),(4328373,12)) s(anc, rk)
    on ca.ancestor_concept_id = s.anc
  union all
  select 4170143, 9
),
sx as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (439727, 4291005, 4012113, 4280828, 132797, 196236, 132736)
),
sc as (
  select st.concept_id, min(st.rk) as rk
  from st
  where st.concept_id not in (select concept_id from sx)
  group by st.concept_id
),
recs as (
  select c.person_id, c.condition_concept_id as cid, c.condition_start_date as dt, c.visit_occurrence_id as vid, c.condition_occurrence_id::bigint as rid
  from @cdm.condition_occurrence c
  where c.condition_concept_id in (select concept_id from sc)
    and (c.condition_status_concept_id is null or c.condition_status_concept_id <> 32906)
  union all
  select o.person_id, o.observation_concept_id, o.observation_date, o.visit_occurrence_id, o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from sc)
    and (o.value_as_concept_id is null or o.value_as_concept_id not in (select concept_id from neg))
    and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
    and not (o.value_as_concept_id is null and coalesce(o.value_as_number, -1) = 0)
    and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','not present','not detected','none','unknown','normal')
  union all
  select o.person_id, o.value_as_concept_id, o.observation_date, o.visit_occurrence_id, o.observation_id::bigint
  from @cdm.observation o
  where o.observation_concept_id in (select concept_id from attr)
    and o.value_as_concept_id in (select concept_id from sc)
    and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
),
cur as (
  select r.person_id, sc.rk, r.dt, i.index_date, (r.vid is not null) as linked, r.rid
  from recs r
  join idx i on i.person_id = r.person_id
  join sc on sc.concept_id = r.cid
  where r.vid in (select visit_occurrence_id from epi)
     or (r.vid is null and r.dt >= i.index_date)
),
pick as (
  select c.person_id, c.rk,
         row_number() over (partition by c.person_id
                            order by case when c.linked then 0 else 1 end, abs(c.dt - c.index_date), c.rk, c.rid desc) as rn
  from cur c
)
select p.person_id from pick p where p.rn = 1 and p.rk = 10
