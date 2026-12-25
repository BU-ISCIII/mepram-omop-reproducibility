with bc as (
  select m.measurement_id, m.person_id
  from @cdm.measurement m
  join @cdm.specimen s on s.specimen_id = m.measurement_event_id
  where m.meas_event_field_concept_id in (1147049, 1147822)
    and m.value_as_concept_id = 9191
    and s.specimen_concept_id in (select descendant_concept_id from @cdm.concept_ancestor
                                  where ancestor_concept_id = 4001225)
),
org as (
  select o.observation_id, o.observation_event_id as measurement_id
  from @cdm.observation o
  where o.obs_event_field_concept_id in (1147138, 1147729)
    and o.observation_event_id in (select measurement_id from bc)
),
pmap as (
  select v.ph, ca.descendant_concept_id as concept_id
  from (values (1,3009403),(1,3025242),(1,3024831),(1,37042456),(1,40657747),(1,37074113),(1,40657990),
               (1,37052798),(1,40657986),
               (2,3009016),(2,3004705),(2,37060998),(2,40657946),(2,37025855),(2,40657979),
               (3,3014271),(3,37042923),(3,40658078),
               (4,3035366),(4,37038447),(4,40657742),
               (5,3022324),(5,37055082),(5,40657994),
               (6,3025361),(6,3027141),(6,37050543),(6,40657820),(6,37030670),(6,40657795),
               (7,3006072),(7,37022081),(7,40657783),
               (8,3024521),(8,37061061),(8,40657813),
               (9,3023143),(9,37048138),(9,40657836),
               (10,3009196),(10,37070099),(10,40657944),
               (11,43533627),(11,37071989),(11,40657818),
               (12,43533628),(12,37075895),(12,40657810)) as v(ph, anc)
  join @cdm.concept_ancestor ca on ca.ancestor_concept_id = v.anc
)
select distinct g.measurement_id as isolate_id, p.ph as phenotype
from org g
join @cdm.measurement r on r.measurement_event_id = g.observation_id
join pmap p on p.concept_id = r.measurement_concept_id
where r.meas_event_field_concept_id in (1147165, 1147762)
  and r.value_as_concept_id = 45878594
