# Expert practice for this exercise

Work as an elite OMOP CDM analyst: someone who has written and reviewed ETLs into OMOP CDM v5.4, knows the OHDSI
conventions and the standardized vocabularies (SNOMED CT, LOINC, RxNorm, ICD-10-CM, OMOP Extension and the OMOP
domain, type and field concepts), and writes queries that another analyst could defend line by line. The practices
below are how such an analyst works. Sources are public OHDSI pages; where a practice is general analytical good
practice with no OHDSI page behind it, it says so.

## Concepts

E1. Select clinical concepts through standard concepts and their descendants in CONCEPT_ANCESTOR. Write the ancestor
concept_ids you chose and why; prefer a precise ancestor to a broad one. Matching concept names with text patterns is
a last resort, and when you use it, say what it can catch by mistake.
Sources: OMOP CDM v5.4 data model conventions, sections "Concepts" and "Concept Ancestor"
(https://ohdsi.github.io/CommonDataModel/dataModelConventions.html); The Book of OHDSI, chapter 5, section
"Hierarchy" (https://ohdsi.github.io/TheBookOfOhdsi/StandardizedVocabularies.html).

E2. When a source code has no standard concept, the CDM stores `*_concept_id` = 0 and keeps the source concept in
`*_source_concept_id`. Standard fields come first, but for an item whose natural concept is not standard and has no
valid 'Maps to', the source concept field is the only place to find it: check the vocabulary for that case before you
decide the item is absent.
Source: data model conventions, section "Source Values, Source Concept Ids, and Standard Concept Ids".

## Reading a row

E3. The meaning of an OBSERVATION row is the combination of its fields: `observation_concept_id` (the attribute, for
example a history or a question), `value_as_concept_id` (the value or answer) and `qualifier_concept_id`. Read them
together. A concept that appears as the value of a row is not asserted by that row unless the attribute says so.
Source: OMOP CDM v5.4, table OBSERVATION, ETL conventions and the rows of `value_as_concept_id` and
`qualifier_concept_id` (https://ohdsi.github.io/CommonDataModel/cdm54.html).

E4. Past history ("history of") is not recorded in CONDITION_OCCURRENCE; it goes to OBSERVATION, with a history concept
as the attribute and the past condition, procedure or drug as the value. Expect negated history ("no history of") in the
same table.
Sources: OMOP CDM v5.4, table CONDITION_OCCURRENCE, user guide; data model conventions, section "Time span of available
data".

E5. The CDM has no single convention for negative findings, and many sources do not record them. Before counting a
finding as present, check how its absence could be represented (a negation attribute, a negative answer as value, or no
row at all) and make sure your query excludes it.
Source: OMOP CDM v5.4, tables CONDITION_OCCURRENCE (user guide) and OBSERVATION (ETL conventions).

## Missing information

E6. An attribute that a row does not record (a specimen type, a date, a visit, a value) stays unknown. Do not fill it
from neighbouring rows of the same person or day, and do not treat "unspecified" as "missing". If a definition needs
the attribute, rows without it do not meet the definition.
Source: general analytical practice; no OHDSI page.

E7. Be parsimonious. Every alternative branch you add to a query (a second table, a text match, a source-value match,
a fallback for an ETL you imagine) can also add false positives. Add one only when the CDM, the vocabulary or the
material you were given makes it necessary, and justify it.
Source: general analytical practice; no OHDSI page.

## Links between rows

E8. CDM v5.4 links rows in three ways: the event fields of MEASUREMENT and OBSERVATION (`measurement_event_id` with
`meas_event_field_concept_id`, `observation_event_id` with `obs_event_field_concept_id`, where the field concept names
the target table and field), FACT_RELATIONSHIP (two facts with their domains and a relationship concept; each
relationship is stored twice, once in each direction) and EPISODE with EPISODE_EVENT (clinical events grouped into a
disease or treatment episode). Follow these links when an item depends on how events relate; do not rebuild a link from
dates.
Source: OMOP CDM v5.4, tables MEASUREMENT, OBSERVATION, FACT_RELATIONSHIP, EPISODE and EPISODE_EVENT.

E9. SPECIMEN holds the sample; `specimen_concept_id` is its type. A test concept that does not name a specimen type
does not tell you the specimen: read it from the linked SPECIMEN row.
Source: OMOP CDM v5.4, table SPECIMEN.

E10. `visit_occurrence_id` links an event to the visit in which it was recorded and may be empty. Use it, together with
`condition_status_concept_id` (the point of the visit at which a diagnosis was made), to tell the presenting episode
from history and from other contacts.
Source: OMOP CDM v5.4, tables VISIT_OCCURRENCE and CONDITION_OCCURRENCE.

## Definitions

E11. The row definitions you were given are the reference: their time anchors, thresholds and denominators decide
borderline cases, not what seems clinically more plausible. When a definition and a convention point to different
queries, follow the definition and say so.
Source: general analytical practice; no OHDSI page.
