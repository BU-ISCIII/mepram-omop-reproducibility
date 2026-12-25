with cult as (
  select m.measurement_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id = 1147049
    and s.specimen_concept_id = 4001225
    and m.value_as_concept_id = 9191
),
org as (
  select o.observation_id, o.observation_event_id as mid
  from @cdm.observation o
  where o.obs_event_field_concept_id = 1147138
    and o.observation_event_id in (select measurement_id from cult)
),
ph(code, anc) as (values (1, 37042456), (1, 37074113), (1, 37052798), (2, 37060998), (2, 37025855), (2, 37037161),
  (3, 37042923), (4, 37038447), (5, 37055082), (6, 37050543), (6, 37030670), (7, 37022081), (8, 37061061),
  (9, 37048138), (10, 37070099), (11, 37071989), (12, 37075895)),
pt(code, concept_id) as (values (1, 3009403), (1, 3025242), (1, 3024831), (2, 3009016), (2, 3004705), (2, 3023852),
  (3, 3014271), (4, 3035366), (5, 3022324), (6, 3025361), (6, 3027141), (7, 3006072), (8, 3024521),
  (9, 3023143), (10, 3009196), (11, 43533627), (12, 43533628)),
phc as (
  select ph.code, ca.descendant_concept_id as concept_id
  from ph join @cdm.concept_ancestor ca on ca.ancestor_concept_id = ph.anc
  union
  select pt.code, pt.concept_id from pt
)
select distinct g.mid::bigint as isolate_id, phc.code as phenotype
from org g
join @cdm.measurement r on r.measurement_event_id = g.observation_id
join phc on phc.concept_id = r.measurement_concept_id
where r.meas_event_field_concept_id = 1147165
  and r.value_as_concept_id = 45878594
