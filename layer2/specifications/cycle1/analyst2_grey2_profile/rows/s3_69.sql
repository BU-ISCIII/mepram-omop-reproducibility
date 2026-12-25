with col as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (4280828, 1243997, 1076330)
),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,4272339,
                      45880729,35818789,4139623,42530718,4142856,42531041,4069590,45884153,
                      4124462,45878582,45878588,4129922,45877986,45884595,4294169,45882470]) as concept_id
)
select o.person_id
from @cdm.observation o
where o.observation_concept_id in (select concept_id from col)
  and coalesce(o.qualifier_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_concept_id, 0) not in (select concept_id from neg)
  and coalesce(o.value_as_number, 1) <> 0
  and lower(trim(coalesce(o.value_as_string, ''))) not in ('0','no','n','false','negative','absent','unknown')
  and exists (select 1 from @cdm.fact_relationship fr
              where (fr.domain_concept_id_1 = 27 and fr.fact_id_1 = o.observation_id
                     and fr.domain_concept_id_2 = 27)
                 or (fr.domain_concept_id_2 = 27 and fr.fact_id_2 = o.observation_id
                     and fr.domain_concept_id_1 = 27))
