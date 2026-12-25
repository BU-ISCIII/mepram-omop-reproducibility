with ed as (select v.person_id, v.visit_start_date from @cdm.visit_occurrence v where v.visit_concept_id in (select ca.descendant_concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id in (9203, 262))),
idx as (select p.person_id, coalesce((select min(e.visit_start_date) from ed e where e.person_id = p.person_id),(select min(v.visit_start_date) from @cdm.visit_occurrence v where v.person_id = p.person_id),(select min(op.observation_period_start_date) from @cdm.observation_period op where op.person_id = p.person_id)) as index_date from @cdm.person p),
epi as (select v.visit_occurrence_id from @cdm.visit_occurrence v join idx i on i.person_id = v.person_id where v.visit_start_date >= i.index_date),
neg as (
  select unnest(array[4188540,45878245,9189,45878583,9190,45880296,4132135,45884086,45878588,4124462,45878582,4272339,45880729,763692,45876662,4139623,4129922,45877986,45876636,4294169,45882470,4301433,4253629,4069590,45884153,4084764,4032324,4030249,40481925]) as concept_id
),
hany as (
  select generate_series(1340204, 1340226) as concept_id
  union
  select unnest(array[4214956,4215685,40770405,3001062,3002660,4160039])
),
abx as (select ca.descendant_concept_id as concept_id from @cdm.concept_ancestor ca where ca.ancestor_concept_id = 21602795)
select d.person_id from @cdm.drug_exposure d join idx i on i.person_id = d.person_id
where (d.drug_concept_id in (select concept_id from abx) or d.drug_source_concept_id in (select concept_id from abx))
  and d.drug_exposure_start_date <= i.index_date + 365
  and (d.drug_exposure_start_date < i.index_date
       or ((d.visit_occurrence_id is null or d.visit_occurrence_id not in (select visit_occurrence_id from epi))
           and (d.drug_exposure_start_date <> i.index_date
                or exists (select 1 from @cdm.drug_exposure d2 where d2.visit_occurrence_id is not null))))
union
select o.person_id from @cdm.observation o join idx i on i.person_id = o.person_id
where o.observation_concept_id in (select concept_id from hany)
  and o.value_as_concept_id in (select concept_id from abx)
  and (o.qualifier_concept_id is null or o.qualifier_concept_id not in (select concept_id from neg))
  and o.observation_date <= i.index_date + 365
