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
cattr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360)),
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181811, 4149606, 1077006, 4326841, 43021261, 43021262, 42537043, 42537216, 42537495, 42537497, 42537540, 764914, 764921, 764924, 37395728, 4201197, 40487398, 763164, 763165)
  union
  select v.c from (values (4258835),(1076394)) v(c)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (81902, 4028062, 196152, 4330222, 43021985, 4126450, 4128368, 4198021, 765865, 763528, 46271136, 43021260, 43021343, 37169696, 4159655, 45763849)
),
clink as (select case when exists (select 1 from @cdm.condition_occurrence c0 where c0.visit_occurrence_id is not null) then 1 else 0 end as linked),
olink as (select case when exists (select 1 from @cdm.observation o0 where o0.visit_occurrence_id is not null) then 1 else 0 end as linked)
select co.person_id
from @cdm.condition_occurrence co join ix on ix.person_id = co.person_id cross join clink
where (co.condition_concept_id in (select concept_id from cs) or co.condition_source_concept_id in (select concept_id from cs))
  and co.condition_start_date >= ix.index_date
  and (co.visit_occurrence_id = ix.ed_visit_id or (co.visit_occurrence_id is null and clink.linked = 0))
union
select o.person_id
from @cdm.observation o join ix on ix.person_id = o.person_id cross join olink
where (
    ((o.observation_concept_id in (select concept_id from cs) or o.observation_source_concept_id in (select concept_id from cs))
      and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
      and coalesce(o.value_as_number, 1) <> 0
      and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present'))
    or (o.observation_concept_id in (select concept_id from cattr) and o.value_as_concept_id in (select concept_id from cs)
      and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)))
  and o.observation_date >= ix.index_date
  and (o.visit_occurrence_id = ix.ed_visit_id or (o.visit_occurrence_id is null and olink.linked = 0))
