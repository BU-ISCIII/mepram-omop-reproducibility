# Isolation audit

One file per analyst, with every tool call: tool (`tool`), detail cut to 400 characters (`detail`) and reason why the audit flagged it, if any (`flag`). `<analyst_folder>` stands for the folder of the analyst, `<analysts_folder>` for the folder that holds the folders of all the analysts, and `<session_temp>` and `<session_folder>` for the temporary folder of the session and the folder in which the application keeps the session. `../engine/audit_isolation.R` generated them from the logs of the agents, which are not distributed (`../engine/README.md`).

The audit flagged 29 of the 3,756 calls. None read files of another analyst, of the project or of the data custodian.

| Calls | Analyst | What they are |
|---|---|---|
| 2 | Cycle 1, analyst 3 (black box); cycle 1, analyst 1 (grey box P) | `which` commands, without a path, that look for installed interpreters |
| 1 | Cycle 1, analyst 2 (grey box B) | `ls` of two Python executables; reads no content |
| 5 | Cycle 3, analysts 2 and 3; cycle 5, analysts 1 and 2 | Reads of the output of the analyst's own commands, which the application had saved in the temporary folder of the session |
| 6 | Cycle 5, analyst 1 | False positives: `awk` commands on the vocabulary of the analyst's own folder, in which the audit took part of the `awk` code for a path |
| 7 | Cycle 2, analyst 1 (grey box B) and analyst 2 (grey boxes P and B); cycle 3, analyst 1 (grey boxes P and B); cycle 4, analyst 2 (grey box B); cycle 5, analyst 1 (grey box B) | `which` commands and `ls` of Python executables or of a system folder, which look for installed interpreters and read no content |
| 3 | Cycle 2, analyst 2 (grey box P); cycle 3, analyst 1 (grey box R) and analyst 2 (grey box P) | Reads of the output of the analyst's own commands, which the application had saved in the folder or the temporary folder of the session |
| 5 | Cycle 3, analyst 1 (grey box P, two); cycle 4, analysts 1 and 2 (grey box B); cycle 5, analyst 1 (grey box P) | False positives: commands on files of the analyst's own folder, in which the audit took part of the code for a path, and one `cd` to a folder that does not exist, followed by one to the analyst's own folder |
