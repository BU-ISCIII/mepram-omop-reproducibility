-- White box: susceptibility measurements attached (1147165) to the organism
select m.measurement_event_id as isolate_id,
       case m.measurement_concept_id when 3025242 then 1 when 3009403 then 1 when 3009016 then 2 when 3014271 then 3
         when 3035366 then 4 when 3022324 then 5 when 3025361 then 6 when 3006072 then 7 when 3024521 then 8
         when 3023143 then 9 when 3009196 then 10 when 43533627 then 11 when 43533628 then 12 end as phenotype
from @cdm.measurement m
where m.meas_event_field_concept_id = 1147165
  and m.measurement_concept_id in (3025242, 3009403, 3009016, 3014271, 3035366, 3022324, 3025361, 3006072, 3024521,
                                   3023143, 3009196, 43533627, 43533628)
