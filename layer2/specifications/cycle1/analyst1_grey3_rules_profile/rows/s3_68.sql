-- s3_68 Prosthetic surgery < last 12 months (item 64 Yes), revised: OBSERVATION 1340218 History of event within 1 year (exact, the window of the item, H2) with value in 37204304 Implantation procedure + desc minus the valve, VP shunt, catheter, nasogastric tube, dialysis sets and 4164278 Catheterization (set unchanged). 1340204 is not read: the item 30 transplant causes (1340204) are under 37204304
with cs as (
  select ca.descendant_concept_id as concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (37204304)
  except
  select ca.descendant_concept_id
  from @cdm.concept_ancestor ca
  where ca.ancestor_concept_id in (4145119, 4102679, 4014682, 42538119, 4165384,
                                   4107114, 4188466,
                                   4124377, 4179206, 4214115, 4052413, 4322380,
                                   4070667, 4035421, 4145656, 36715149, 4257824,
                                   4063122, 4227418,
                                   4120120, 46273700, 40480136, 4019967, 4324124, 4080169, 40482357,
                                   4164278)
)
select distinct o.person_id
from @cdm.observation o
where o.observation_concept_id = 1340218
  and o.value_as_concept_id in (select concept_id from cs)
