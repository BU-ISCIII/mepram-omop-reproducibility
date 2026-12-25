# =============================================================================
# transcribe_blocks.R: copies, unchanged, the files that an analyst delivers as blocks
# "=== FILE: spec/<path> === ... === END FILE ===" in its replies
# -----------------------------------------------------------------------------
# Reads the JSONL log of the analyst agent, takes only the final reply of each turn (the SubagentHandback call or, if
# there is none, the message that ends with stop_reason = end_turn), saves each full reply for the audit and writes each
# block to the folder of the specification. A later block with the same path replaces the earlier one.
# Only mechanical change: if the content of a block starts and ends with a Markdown code fence (```), those two lines are
# removed and this is noted in the log.
# Usage: Rscript transcribe_blocks.R <log.jsonl> <spec_folder> <replies_folder> [first_reply]
#   first_reply: number of the first final reply to transcribe (default 1)
# =============================================================================
a <- commandArgs(TRUE)
if (length(a) < 3) stop("Usage: transcribe_blocks.R <log.jsonl> <spec_folder> <replies_folder>")
reg <- a[1]; spec <- a[2]; resp_dir <- a[3]; first <- if (length(a) >= 4) as.integer(a[4]) else 1L
dir.create(spec, showWarnings = FALSE, recursive = TRUE); dir.create(resp_dir, showWarnings = FALSE, recursive = TRUE)
x <- readLines(reg, warn = FALSE, encoding = "UTF-8")
texts <- list(); fin <- character(); ord <- character()
for (l in x) {
  j <- tryCatch(jsonlite::fromJSON(l, simplifyVector = FALSE), error = function(e) NULL)
  if (is.null(j) || !identical(j$type, "assistant")) next
  m <- j$message; id <- if (is.null(m$id)) j$uuid else m$id
  if (!id %in% ord) ord <- c(ord, id)
  for (cc in m$content) {
    if (identical(cc$type, "text")) texts[[id]] <- c(texts[[id]], cc$text)
    # The agent delivers its final reply with the SubagentHandback tool (field message)
    if (identical(cc$type, "tool_use") && identical(cc$name, "SubagentHandback") && is.character(cc$input$message)) {
      hb <- paste0(id, "#handback", length(fin)); ord <- c(ord, hb); texts[[hb]] <- cc$input$message; fin <- c(fin, hb)
    }
  }
  if (identical(m$stop_reason, "end_turn")) fin <- c(fin, id)
}
finals <- ord[ord %in% fin & ord %in% names(texts)]
cat("Final replies:", length(finals), "\n")
log_rows <- list()
for (k in seq_along(finals)[seq_along(finals) >= first]) {
  txt <- paste(texts[[finals[k]]], collapse = "\n")
  writeLines(txt, file.path(resp_dir, sprintf("reply_%02d.md", k)), useBytes = TRUE)
  lin <- strsplit(txt, "\n", fixed = TRUE)[[1]]
  lin <- sub("\r$", "", lin)
  ini <- grep("^=== FILE: .+ ===\\s*$", lin)
  for (i in ini) {
    path <- sub("^=== FILE: (.+) ===\\s*$", "\\1", lin[i])
    f <- which(lin == "=== END FILE ===" | grepl("^=== END FILE ===\\s*$", lin))
    f <- f[f > i][1]
    if (is.na(f)) { log_rows[[length(log_rows) + 1]] <- data.frame(reply = k, path = path, bytes = NA, md5 = NA, note = "not closed"); next }
    body <- if (f - i > 1) lin[(i + 1):(f - 1)] else character()
    note <- ""
    if (length(body) >= 2 && grepl("^```", body[1]) && grepl("^```\\s*$", body[length(body)])) {
      body <- body[-c(1, length(body))]; note <- "code fence removed"
    }
    if (!grepl("^spec/[A-Za-z0-9_./-]+$", path) || grepl("\\.\\.", path)) {
      log_rows[[length(log_rows) + 1]] <- data.frame(reply = k, path = path, bytes = NA, md5 = NA, note = "path rejected"); next
    }
    target <- file.path(spec, sub("^spec/", "", path))
    dir.create(dirname(target), showWarnings = FALSE, recursive = TRUE)
    con <- file(target, open = "wb"); writeLines(body, con, sep = "\n", useBytes = TRUE); close(con)
    log_rows[[length(log_rows) + 1]] <- data.frame(reply = k, path = path, bytes = file.size(target),
                                                   md5 = unname(tools::md5sum(target)), note = note)
  }
}
r <- if (length(log_rows)) do.call(rbind, log_rows) else data.frame()
write.csv(r, file.path(resp_dir, "transcription.csv"), row.names = FALSE)
cat("Blocks:", nrow(r), "| distinct paths:", length(unique(r$path)), "| notes:", sum(r$note != ""), "\n")
