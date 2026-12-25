-- s3_86 Site of infection ENT (item 45 = 9): site row (S1, status 32890) in desc 4181583 Upper respiratory infection, 4044878 Infection of ear, 4283893 Sinusitis, 4226263 Pharyngitis, 372328 Otitis media
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4181583, 4044878, 4283893, 4226263, 372328)
)
select distinct co.person_id
from @cdm.condition_occurrence co
where co.condition_status_concept_id = 32890
  and co.condition_concept_id in (select concept_id from cs)
