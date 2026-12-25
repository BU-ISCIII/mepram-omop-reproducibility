-- s3_70 Non-prosthetic surgery < last 12 months (item 63 Yes): history row (H2, any window) with value in desc 4301351 Surgical procedure minus implantation, insertion, ambulatory surgery, catheterization and the device and dialysis sets; No-row persons removed (H3)
with h as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id = 1340204
),
cs as (
  select descendant_concept_id as concept_id from @cdm.concept_ancestor where ancestor_concept_id in (4301351)
  except
  select descendant_concept_id from @cdm.concept_ancestor
  where ancestor_concept_id in (37204304, 37204303, 4004517, 4164278,
                                4145119, 4102679, 4014682, 42538119, 4165384, 4107114, 4188466,
                                4124377, 4179206, 4214115, 4052413, 4322380,
                                4070667, 4035421, 4145656, 36715149, 4257824, 4063122, 4227418,
                                4120120, 46273700, 40480136, 4019967, 4324124, 4080169, 40482357)
)
select o.person_id from @cdm.observation o
where o.observation_concept_id in (select concept_id from h)
  and o.value_as_concept_id in (select concept_id from cs)
except
select o.person_id from @cdm.observation o
where o.observation_concept_id in (40481925, 4166732)
  and o.value_as_concept_id in (select concept_id from cs)
