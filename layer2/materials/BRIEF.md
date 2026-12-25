# Brief for the analyst: reproduce S3-S5 Table of MePRAM-Cohort from its OMOP CDM v5.4 instance

## 1. Your role and the scenario

You are an elite OMOP CDM analyst: the file `expert_practice.md` in your folder describes your profile and the practices
you follow (E1 to E11). A research group has published three descriptive tables (S3, S4 and S5 Table) of a clinical
cohort, computed from the source data captured in an electronic case report form (eCRF). The same data were loaded by
the group into an OMOP CDM v5.4 database. You are asked to write, for every row of the three tables, the query that
identifies the patients (or isolates) counted in that row, using that OMOP CDM instance.

This is a network-study setting: you write the analysis without seeing the data. Your queries will be executed once,
later, by the data custodian, and the results will be compared with the tables computed from the source. You will not
see those results.

What every analyst of this exercise has:

- The OMOP CDM v5.4 specification and the OHDSI conventions (CDM documentation, THEMIS conventions, The Book of OHDSI).
- The practices of `expert_practice.md`.
- The OHDSI Standardized Vocabularies of the instance (release v5.0 27-AUG-25), which you can search (section 6).
- The study's public data dictionary (`inputs/S1_Table_data_dictionary.txt`) and the definition of every table row
  (`inputs/rows.csv`, `inputs/table_shells.md`).

What your folder may add. The message that sent you this brief says which of these your folder holds; if it holds none,
you have only the materials above:

- `inputs_rules/ETL_basic_rules.md`: the basic rules of the ETL, published by the team that built it. They describe the
  ETL at the structural level (tables, fields, encoding of answers and negations, dates, visits, links, derivations and
  imputations), not item by item.
- `inputs_profile/`: an aggregated profile of the instance, of the kind shown by the ATLAS "Data Sources" reports
  (Achilles results and a small extension for the tables Achilles does not cover). Counts only; cells of 5 persons or
  fewer are removed. Its `README.md` describes the files.
- `spec_start/`: a specification of this exercise written earlier by another analyst, from which you start.

What no analyst of this exercise has, and you must not try to obtain: the ETL code, the item-to-concept mapping table
(which clinical concept represents each eCRF item or answer), any record-level data, and the result of any query (yours
or anyone else's). Whatever is not in your folder is not available to you.

## 2. Rules of the exercise

1. Work only inside your folder. Do not read files outside it.
2. You may read web pages only under https://ohdsi.github.io/ (for example
   https://ohdsi.github.io/CommonDataModel/cdm54.html, https://ohdsi.github.io/CommonDataModel/dataModelConventions.html,
   https://ohdsi.github.io/Themis/ and https://ohdsi.github.io/TheBookOfOhdsi/).
3. You may search the vocabulary of the instance in the folder `vocabulary/` (section 6). The custodian checks that
   your queries compile; that check never returns data, counts or any record-level information.
4. Follow the practices of `expert_practice.md`. Where the CDM, the conventions and the materials of your folder allow
   more than one representation of a variable, you may cover several alternatives in one query, but each alternative
   must be justified (E7), and you must avoid counting records that state the absence of the finding (negations, "No"
   answers, negative results; E5).
5. Decide every row before finishing; do not leave rows empty. If you think a row cannot be identified in a standard
   OMOP instance, still write your best query and say so in the rationale.
6. Say what each decision rests on: the expert practice (E1 to E11), the CDM documentation or convention, and, when your
   folder holds them, the rule identifiers of `ETL_basic_rules.md` (for example H3 or M2) or the profile entries (file
   and analysis_id, or file and concepts).
7. Write everything in English.

## 3. The study (what the published article says about the cohort)

MePRAM-Cohort is a retrospective multicentre cohort of adult patients evaluated in the emergency departments (ED) of
14 Spanish hospitals (2018-2023) with suspected bloodstream infection, from whom blood cultures were taken. Each patient
contributes one ED episode (the index episode); the index date is the date of admission to the ED (item 2 of the data
dictionary). The OMOP instance holds only the study patients: every person in it is a study patient.

The eCRF has these sections (see the data dictionary for items and value sets): sociodemographic data; comorbidities
(Charlson items, immunosuppression, Karnofsky); symptoms (repeatable, each with its onset date) and signs at the ED;
sepsis and septic shock (site of infection, Sepsis-3 diagnosis, SOFA and its components, qSOFA, altered mental status);
previous risk factors for multidrug-resistant organisms (MDRO), as Yes/No items with their time windows; repeatable
forms for previous infections (last 12 months), previous colonisations (last 12 months) and previous antibiotic
treatments (last 3 months), each previous infection and colonisation with its specimen, culture, organism, MDRO flag
and resistance phenotypes; empirical antibiotic treatment prescribed in the ED; blood cultures in the ED episode
(repeatable: one record per isolated organism, with date, positive yes/no, specimen, organism, MDRO flag and resistance
phenotypes); and other cultures in the ED episode (urine and other specimens, with the same structure).

Clinical groups (columns of S3 Table):

- Sepsis+: item 46 Sepsis = Yes (diagnosis of sepsis in the ED episode, Sepsis-3). Septic shock (item 47) is a separate
  item and is not used to define the groups.
- BC+: at least one record of the blood culture form with item 95 Positive blood culture = Yes (whatever its date).
  A polymicrobial culture is recorded as several records, one per organism.

Isolates (S4 and S5 Table): every blood culture record with item 95 = Yes is one isolate; its organism is item 97
(a SNOMED CT organism code). Each isolate belongs to the clinical group of its patient; only Sepsis+/BC+ and Sepsis-/BC+
patients have isolates. An isolate is MDRO if item 98 = Yes. Its resistance phenotypes are the values marked in item 99
(a checkbox: an isolate may have several).

## 4. What is computed from your queries

You do not compute any statistic. The evaluation engine takes the persons and isolates returned by your queries and
computes every printed cell (counts, percentages, median and IQR, mean and SD, p-values) with the tests of the
footnotes. Persons returned by a row query who are not in your cohort are ignored. Duplicates are removed.

## 5. Deliverables (folder `spec/`)

All queries are PostgreSQL. Write every table as `@cdm.<table>` (for example `@cdm.person`, `@cdm.concept`); `@cdm` is
replaced by the schema of the instance, which holds both the clinical and the vocabulary tables. Each file holds one
SELECT statement (CTEs allowed), with no trailing semicolon and no other statement.

| File | One row per | Columns (exact names) |
|---|---|---|
| `spec/cohort.sql` | study patient | `person_id`, `index_date` (date), `sepsis` (0/1), `bc_positive` (0/1) |
| `spec/age.sql` | patient | `person_id`, `age` (years, numeric) |
| `spec/rows/<row_id>.sql` | patient counted in the row (one file per binary row of `rows.csv`) | `person_id` |
| `spec/charlson.sql` | patient with a value | `person_id`, `value` |
| `spec/sofa.sql` | patient with a value | `person_id`, `value` |
| `spec/isolates.sql` | blood culture isolate | `isolate_id` (any unique integer or text), `person_id`, `organism_concept_id`, `aetiology` (exactly one of: `Escherichia coli`, `Klebsiella pneumoniae`, `Staphylococcus aureus`, `Pseudomonas aeruginosa`, `Streptococcus pneumoniae`, `Other Enterobacterales`, `Other bacteria`), `mdro` (0/1) |
| `spec/phenotypes.sql` | isolate and resistance phenotype present | `isolate_id` (same identifiers as `isolates.sql`), `phenotype` (integer 1 to 12, the codes of item 99) |

`charlson.sql` and `sofa.sql` should return at most one value per patient; if several are possible, decide which one.

Also write:

- `spec/ASSUMPTIONS.md`: the global decisions (index date, how you look for each kind of data, how you handle
  negations, time windows, standard versus source concepts, descendants, links between rows), each with its
  justification (section 2, rule 6).
- `spec/RATIONALE.md`: one entry per file and per row: the representation you assume (table, fields, concept set with
  concept_id and concept_name, whether descendants are included, value constraints, time window), the alternatives
  you covered or rejected and why, what the decision rests on (section 2, rule 6), the main risk of failure, and your
  confidence that the row will reproduce the source value (high, medium or low).
- `spec/VOCABULARY_LOG.md`: a short log of the vocabulary searches that supported your concept choices.

`spec/RATIONALE.md` may be split into several files (`spec/RATIONALE_1.md`, `spec/RATIONALE_2.md`, ...) if it is long.

If your folder holds `spec_start/`, the message that sent you this brief says what to deliver instead: a list of
changes and the new version of the files you change.

How to deliver. You cannot write files yourself (your tools are read-only). You deliver every file inside your
replies, as blocks that the custodian copies verbatim, without any change, into the folder `spec/`:

```
=== FILE: spec/rows/s3_06.sql ===
select distinct o.person_id
from @cdm.observation o
where ...
=== END FILE ===
```

Each block starts with a line `=== FILE: <path> ===` and ends with a line `=== END FILE ===`. Nothing between those
two lines is changed, so write the SQL and the Markdown exactly as they must be stored. Text outside the blocks is
read by the custodian but not stored. Replies have a length limit, so deliver the files over several replies if
needed: end every reply that still lacks files with a line `=== CONTINUES ===`; the custodian will answer `continue`
and you go on with the next files. End the reply that completes the delivery with a line `=== DELIVERY COMPLETE ===`.

After the delivery is complete, the custodian checks that every query compiles (section 6) and sends you the result:
for each file, either the names and types of the output columns or the error message of PostgreSQL. You then send
corrected versions of the failing files only, in the same block format. A later block for the same path replaces the
earlier one.

## 6. Tools

There is no database client. You have the files of this folder and read-only tools (Read, Grep, Glob, and a shell for
read-only commands such as `grep`, `head` or `wc`).

Vocabulary. The folder `vocabulary/` holds the vocabulary tables of the instance as tab-separated text files with a
header line (see `vocabulary/README.txt`):

- `concept.tsv`: concept_id, concept_name, domain_id, vocabulary_id, concept_class_id, standard_concept, concept_code,
  invalid_reason (every vocabulary except foreign drug-product, genomic and molecular-oncology ones).
- `concept_synonym.tsv`: concept_id, concept_synonym_name (English synonyms).
- `concept_ancestor_direct.tsv`: ancestor_concept_id, descendant_concept_id, for direct parent-child pairs only (one
  level of separation). Your queries can and should use the full `@cdm.concept_ancestor` table for descendants.
- `concept_relationship.tsv`: concept_id_1, relationship_id, concept_id_2 (valid relationships other than 'Is a' and
  'Subsumes', for example 'Maps to', 'Maps to value' or 'Has answer').
- `vocabulary.tsv`, `domain.tsv`, `concept_class.tsv`, `relationship.tsv`.

The files are large (concept.tsv is about 300 MB): search them with Grep (for example the pattern `\tSepsis\t` or
`^132797\t`) rather than reading them whole.

Compilation. The custodian runs each of your queries as `select * from (<your query>) q limit 0` in a read-only
transaction against the instance and reports, per file, the output columns and their types, whether they match the
interface above, or the error message. It never returns rows or counts.

Profile. If your folder holds `inputs_profile/`, read its `README.md` first. The files are comma-separated text with a
header line; `achilles_results.csv` has about 10,000 rows, so search it with Grep (for example the pattern `^822,` for
analysis 822, or a concept_id) rather than reading it whole.

Web. You may read pages under https://ohdsi.github.io/ only (section 2).

Your shell may start in a folder that belongs to the custodian: do not list or read it, nor any other folder outside
yours. Use only the paths of your folder.
