with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 37162916
  union
  select v.c from (values (4178904),(4166729),(4141062),(40263096),(4273765),(40616788)) v(c)
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470)),
cur_attr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360)),
vit(concept_id) as (values (3020891),(4302666),(45771331),(3006322),(3022060),(3025085),(3025163)),
vval as (select concept_id from cs union select v.c from (values (437663),(4328749),(45876384),(4084765),(4146067),(36032515),(1620380)) v(c))
select co.person_id from @cdm.condition_occurrence co
where co.condition_concept_id in (select concept_id from cs) or co.condition_source_concept_id in (select concept_id from cs)
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from cs) or o.observation_source_concept_id in (select concept_id from cs))
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','negativo','absent','ausente','none','not present')
union
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from cur_attr) and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
union
select m.person_id from @cdm.measurement m
where (m.measurement_concept_id in (select concept_id from cs) or m.measurement_source_concept_id in (select concept_id from cs))
  and coalesce(m.value_as_concept_id, 0) not in (select concept_id from neg) and coalesce(m.value_as_number, 1) <> 0
union
select m.person_id from @cdm.measurement m
where (m.measurement_concept_id in (select concept_id from vit) or m.measurement_source_concept_id in (select concept_id from vit))
  and m.value_as_concept_id in (select concept_id from vval)
union
select o.person_id from @cdm.observation o
where (o.observation_concept_id in (select concept_id from vit) or o.observation_source_concept_id in (select concept_id from vit))
  and o.value_as_concept_id in (select concept_id from vval)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
