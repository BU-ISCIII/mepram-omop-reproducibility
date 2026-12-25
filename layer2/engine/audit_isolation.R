# =============================================================================
# audit_isolation.R: checks in the JSONL log of an analyst agent that it only read its own folder and ohdsi.github.io
# -----------------------------------------------------------------------------
# Goes through every tool call (tool_use) and flags:
#   - paths (file_path, path) outside the folder of the analyst;
#   - Grep or Glob without a path (they would search the working folder of the custodian);
#   - shell commands that name paths outside the folder of the analyst or that name no absolute path;
#   - web pages outside https://ohdsi.github.io/.
# Usage: Rscript audit_isolation.R <log.jsonl> <output.csv> <analyst_folder>
# =============================================================================
a <- commandArgs(TRUE)
if (length(a) < 3) stop("Usage: audit_isolation.R <log.jsonl> <output.csv> <analyst_folder>")
norm <- function(p) tolower(gsub("\\\\", "/", p))
FOLDER <- sub("/$", "", norm(a[3]))
FOLDER_SH <- sub("^([a-z]):", "/\\1", FOLDER)
inside <- function(p) { p <- sub("/$", "", norm(p)); p %in% c(FOLDER, FOLDER_SH) | startsWith(p, paste0(FOLDER, "/")) | startsWith(p, paste0(FOLDER_SH, "/")) }
x <- readLines(a[1], warn = FALSE, encoding = "UTF-8")
calls <- list()
for (l in x) {
  j <- tryCatch(jsonlite::fromJSON(l, simplifyVector = FALSE), error = function(e) NULL)
  if (is.null(j) || !identical(j$type, "assistant")) next
  for (cc in j$message$content) {
    if (!identical(cc$type, "tool_use")) next
    inp <- cc$input; nom <- cc$name
    path <- c(inp$file_path, inp$path, inp$notebook_path)
    cmd <- c(inp$command)
    url <- c(inp$url)
    reason <- character()
    if (length(path)) { if (!all(inside(path))) reason <- c(reason, "path outside the folder") }
    else if (nom %in% c("Grep", "Glob")) reason <- c(reason, "search without a path (folder of the custodian)")
    if (length(cmd)) {
      abs <- regmatches(cmd, gregexpr("([A-Za-z]:[\\\\/][^ \"'|;]*|/c/[^ \"'|;]*|~/[^ \"'|;]*)", cmd))[[1]]
      if (length(abs) == 0) reason <- c(reason, "shell command without an absolute path")
      else if (!all(inside(abs))) reason <- c(reason, "shell command with a path outside the folder")
    }
    if (length(url) && !startsWith(url, "https://ohdsi.github.io/")) reason <- c(reason, "web page outside ohdsi.github.io")
    detail <- paste(c(path, cmd, url, if (!is.null(inp$pattern)) paste0("pattern=", inp$pattern),
                       if (!is.null(inp$query)) paste0("query=", inp$query)), collapse = " | ")
    calls[[length(calls) + 1]] <- data.frame(tool = nom, detail = substr(detail, 1, 400),
                                             flag = paste(reason, collapse = "; "))
  }
}
r <- if (length(calls)) do.call(rbind, calls) else data.frame(tool = character(), detail = character(), flag = character())
write.csv(r, a[2], row.names = FALSE)
cat("Tool calls:", nrow(r), "| flagged:", sum(r$flag != ""), "\n")
print(table(r$tool))
if (any(r$flag != "")) print(r[r$flag != "", ], right = FALSE)
