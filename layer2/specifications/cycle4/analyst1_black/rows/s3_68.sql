with
cs as (
  select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (1242869, 4205702)
  except
  select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 4102679
  union
  select v.c from (values (37204304),(4041259),(4189532)) v(c)
),
neg(concept_id) as (values (4188540),(45878245),(4132135),(4253629),(45878588),(9189),(45878583),(9190),(45880296),(4124462),(45878582),(4272339),(45880729),(4032324),(4139623),(42530718),(4142856),(42531041),(4101110),(36307742),(4129922),(45877986),(4294169),(45882470)),
attr(concept_id) as (values (4160001),(3027027),(3025141),(4206460),(3049423),(3013360),(1340204),(4214956),(4188893),(4215685),(3001062),(4160039),(3035885))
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
where o.observation_concept_id in (select concept_id from attr) and o.value_as_concept_id in (select concept_id from cs)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.observation_source_concept_id, 0) not in (35225431, 45581095)
union
select pr.person_id from @cdm.procedure_occurrence pr
where pr.procedure_concept_id in (select concept_id from cs) or pr.procedure_source_concept_id in (select concept_id from cs)
union
select de.person_id from @cdm.device_exposure de
where de.device_concept_id in (select concept_id from cs) or de.device_source_concept_id in (select concept_id from cs)
