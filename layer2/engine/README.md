# Programs of the second layer

| Program | What it does |
|---|---|
| `engine.R` | Runs a specification on the instance, computes S3-S5 Table with the functions of the first layer and compares them with the REDCap export or, with `MEPRAM_REFERENCE=omop`, with the OMOP translation of the first layer |
| `make_white_box.R` | Writes the white-box specification. No database needed |
| `make_vote.R` | Writes the vote specification of a cycle. No database needed |
| `compile_check.R` | Checks that each query compiles, without returning rows or counts |
| `extract_vocabulary.R` | Copies the vocabulary of the instance to text files |
| `profile_achilles.R` | Aggregated profile of the instance (Achilles and extension) |
| `transcribe_blocks.R` | Copies the files that an analyst delivered in its replies |
| `audit_isolation.R` | Isolation audit of the log of an analyst |

`transcribe_blocks.R` and `audit_isolation.R` read the session logs of the analysts, which are not distributed: they hold the complete conversations, with paths and settings of the computer on which they ran. The two programs are included to show how the specifications were copied and audited. The delivered files are in `../specifications/` and the audits in `../audits/`.

The header of each program gives its usage. The engine writes the files described in `../results/README.md`.
