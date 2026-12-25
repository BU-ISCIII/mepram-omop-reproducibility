-- SNOMED concepts of the taxonomic roots (Enterobacterales 417937002, Domain
-- Bacteria 409822003, Fungi 414561005) and of the five species named in
-- S4 Table, and the ancestor links from the roots to the
-- organisms isolated in blood cultures.
select 'concept' as kind,
       concept_id as id_1,
       null::integer as id_2,
       concept_code
from @cdm.concept
where vocabulary_id = 'SNOMED'
  and concept_code in ('417937002', '409822003', '414561005',
                       '112283007', '56415008', '3092008', '52499004', '9861002')
union all
select 'ancestor' as kind,
       ca.ancestor_concept_id as id_1,
       ca.descendant_concept_id as id_2,
       null as concept_code
from @cdm.concept_ancestor ca
where ca.ancestor_concept_id in (select concept_id from @cdm.concept
                                 where vocabulary_id = 'SNOMED'
                                   and concept_code in ('417937002', '409822003', '414561005'))
  and ca.descendant_concept_id in (select distinct observation_concept_id
                                   from @cdm.observation
                                   where obs_event_field_concept_id = 1147138);
