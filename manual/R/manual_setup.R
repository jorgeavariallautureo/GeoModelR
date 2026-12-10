# Setup for the BioContinuum User Manual.
# Sourced by BioContinuum_manual.Rmd before any chapter runs.

# ---- knitr: chunk defaults --------------------------------------------------
knitr::opts_chunk$set(
  comment    = "#>",
  fig.align  = "center",
  fig.pos    = "H",
  out.width  = "100%",
  dpi        = 200,
  dev        = "ragg_png",
  fig.width  = 7,
  fig.height = 4.2,
  message    = TRUE,
  warning    = TRUE,
  tidy       = FALSE
)
options(width = 84, digits = 6, scipen = 2)

# ---- Paths shown in printed output -------------------------------------------
# Printed output is real, but absolute paths depend on the computer that built
# the manual. They are shortened: the working folder becomes "./" and the R
# library becomes "<R library>/".
.gm_work_dir <- normalizePath(getwd(), winslash = "/")
.gm_lib_dirs <- normalizePath(.libPaths(), winslash = "/")
gm_set_work_dir <- function(path) {
  .gm_work_dir <<- normalizePath(path, winslash = "/")
}

.gm_shorten_paths <- function(x) {
  for (d in .gm_lib_dirs)
    x <- gsub(d, "<R library>", x, fixed = TRUE)
  x <- gsub(paste0(.gm_work_dir, "/"), "./", x, fixed = TRUE)
  x <- gsub(.gm_work_dir, ".", x, fixed = TRUE)
  x
}

# ---- Long outputs: keep the first and last lines ------------------------------
# Chunk option out.lines = c(head, tail).
.gm_trim_lines <- function(x, keep) {
  if (is.null(keep)) return(x)
  lines <- strsplit(x, "\n", fixed = TRUE)[[1]]
  if (length(lines) <= sum(keep) + 1) return(x)
  out <- c(utils::head(lines, keep[1]), "#> ...",
           if (keep[2] > 0) utils::tail(lines, keep[2]))
  paste0(paste(out, collapse = "\n"), "\n")
}

# ---- Output hooks: printed output in boxes -------------------------------------
.gm_verb_open  <- "\\begin{Verbatim}[breaklines, breakanywhere, fontsize=\\small, formatcom=\\color{gmInk}]"
.gm_wrap <- function(x, env) {
  if (!grepl("\n$", x)) x <- paste0(x, "\n")
  paste0("\n\n```{=latex}\n\\begin{", env, "}\n", .gm_verb_open, "\n", x,
         "\\end{Verbatim}\n\\end{", env, "}\n```\n\n")
}
.gm_out_hook <- function(env) {
  function(x, options) .gm_wrap(.gm_shorten_paths(x), env)
}
knitr::knit_hooks$set(
  output  = .gm_out_hook("gmoutput"),
  message = .gm_out_hook("gmoutput"),
  warning = .gm_out_hook("gmwarning"),
  error   = .gm_out_hook("gmwarning"),
  # Merge neighbouring boxes of the same kind into one, then trim long output.
  chunk   = function(x, options) {
    for (env in c("gmoutput", "gmwarning")) {
      pat <- paste0("\\\\end\\{Verbatim\\}\n\\\\end\\{", env, "\\}\n```\n+",
                    "```\\{=latex\\}\n\\\\begin\\{", env, "\\}\n",
                    "\\\\begin\\{Verbatim\\}\\[[^]]*\\]\n")
      x <- gsub(pat, "", x)
    }
    if (!is.null(options$out.lines)) {
      x <- gsub("(?s)(\\\\begin\\{Verbatim\\}\\[[^]]*\\]\n)(.*?)(\\\\end\\{Verbatim\\})",
                "\\1\001\\2\002\\3", x, perl = TRUE)
      parts <- regmatches(x, gregexpr("\001[^\002]*\002", x))[[1]]
      for (p in parts) {
        body <- substr(p, 2, nchar(p) - 1)
        x <- sub(p, .gm_trim_lines(body, options$out.lines), x, fixed = TRUE)
      }
    }
    x
  }
)

# ---- A box for the contents of a text file (BuildMaps files, CSVs) -----------
show_file <- function(path, n = NULL, tail = 0, label = basename(path)) {
  lines <- readLines(path, warn = FALSE)
  if (!is.null(n) && length(lines) > n + tail + 1)
    lines <- c(utils::head(lines, n), "...",
               if (tail > 0) utils::tail(lines, tail))
  lines <- gsub("\t", "    ", lines, fixed = TRUE)
  label <- gsub("([_&%#$])", "\\\\\\1", toupper(label))
  cat("\n\n```{=latex}\n\\begin{gmfile}{", label, "}\n", .gm_verb_open, "\n",
      paste(lines, collapse = "\n"), "\n\\end{Verbatim}\n\\end{gmfile}\n```\n\n",
      sep = "")
}

# ---- Figure style for the manual's own figures ---------------------------------
gm_col <- c(ink = "#22313F", accent = "#1F6F78", land = "#E3D5B0",
            ocean = "#D6E6EE", node = "#D95F02", grey = "#9AA5AB",
            light = "#EEF2F4", mask1 = "#2C7FB8", mask0 = "#EDF1F3")

theme_manual <- function(base_size = 10) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      text             = ggplot2::element_text(colour = gm_col[["ink"]]),
      plot.title       = ggplot2::element_text(face = "bold", size = base_size + 1),
      plot.subtitle    = ggplot2::element_text(colour = "#5F6B73"),
      axis.title       = ggplot2::element_text(colour = "#5F6B73"),
      axis.text        = ggplot2::element_text(colour = "#5F6B73"),
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major = ggplot2::element_line(colour = "#E4E9EC", linewidth = 0.3),
      legend.position  = "bottom",
      strip.text       = ggplot2::element_text(face = "bold", hjust = 0)
    )
}

# ---- Function reference generated from the installed help pages ----------------
.rd_db <- function() tools::Rd_db("BioContinuum")

.rd_tag <- function(x) {
  t <- attr(x, "Rd_tag")
  if (is.null(t)) "" else t
}

.md_escape <- function(s) {
  s <- gsub("\\", "\\textbackslash ", s, fixed = TRUE)
  s <- gsub("([$*<>#`|])", "\\\\\\1", s)
  s
}

# Rd -> markdown, enough for the BioContinuum help pages
.rd_md <- function(x, code = FALSE) {
  tag <- .rd_tag(x)
  kids <- function(y, code = FALSE) paste(vapply(y, .rd_md, "", code = code), collapse = "")
  switch(tag,
    "TEXT"      = if (code) x[[1]] else .md_escape(x[[1]]),
    "RCODE"     = x[[1]],
    "VERB"      = x[[1]],
    "COMMENT"   = "",
    "\\code"    = , "\\file" = , "\\samp" = , "\\option" = , "\\env" = ,
    "\\var"     = {
      inner <- gsub("\n", " ", kids(x, code = TRUE))
      inner <- gsub("^ +| +$", "", inner)
      if (grepl("`", inner, fixed = TRUE)) paste0("`` ", inner, " ``")
      else paste0("`", inner, "`")
    },
    "\\link"    = kids(x, code),
    "\\linkS4class" = kids(x, code),
    "\\pkg"     = kids(x, code),
    "\\emph"    = paste0("*", kids(x, code), "*"),
    "\\strong"  = , "\\bold" = paste0("**", kids(x, code), "**"),
    "\\dQuote"  = paste0("\u201c", kids(x, code), "\u201d"),
    "\\sQuote"  = paste0("\u2018", kids(x, code), "\u2019"),
    "\\R"       = "R",
    "\\dots"    = , "\\ldots" = "...",
    "\\cr"      = "  \n",
    "\\eqn"     = {
      e <- trimws(kids(x[1], TRUE))
      map <- c("\\pm" = "\u00b1", "\\le" = "\u2264", "\\ge" = "\u2265",
               "\\times" = "\u00d7")
      if (e %in% names(map)) map[[e]] else paste0("`", e, "`")
    },
    "\\url"     = paste0("<", kids(x, TRUE), ">"),
    "\\href"    = paste0("[", kids(x[[2]], code), "](", kids(x[[1]], TRUE), ")"),
    "\\doi"     = paste0("[doi:", kids(x, TRUE), "](https://doi.org/", kids(x, TRUE), ")"),
    "\\itemize" = , "\\enumerate" = {
      bullet <- if (tag == "\\itemize") "- " else "1. "
      out <- ""; cur <- NULL
      for (el in x) {
        if (.rd_tag(el) == "\\item") {
          if (!is.null(cur)) out <- paste0(out, bullet, .squash(cur), "\n")
          cur <- ""
        } else if (!is.null(cur)) cur <- paste0(cur, .rd_md(el, code))
      }
      if (!is.null(cur)) out <- paste0(out, bullet, .squash(cur), "\n")
      paste0("\n\n", out, "\n")
    },
    "\\describe" = {
      out <- ""
      for (el in x) if (.rd_tag(el) == "\\item")
        out <- paste0(out, "- **", .squash(.rd_md(el[[1]], code)), "**: ",
                      .squash(kids(el[[2]], code)), "\n")
      paste0("\n\n", out, "\n")
    },
    "\\preformatted" = paste0("\n\n```\n", kids(x, TRUE), "\n```\n\n"),
    "\\tabular" = kids(x[[2]], code),
    "\\tab"     = " | ",
    "\\method"  = paste0(kids(x[[1]], TRUE)),
    "\\S3method" = paste0(kids(x[[1]], TRUE)),
    "\\special" = kids(x, TRUE),
    kids(x, code)
  )
}

# Collapse single newlines and runs of spaces, keep paragraph breaks
.squash <- function(s) {
  s <- gsub("[ \t]*\n[ \t]*\n[ \t\n]*", "\001", s)
  s <- gsub("[ \t]*\n[ \t]*", " ", s)
  s <- gsub("[ ]{2,}", " ", s)
  s <- gsub("\001", "\n\n", s)
  trimws(s)
}

# Paragraph-aware squash: keep list blocks (lines starting with "- " or "1. ")
.para <- function(s) {
  blocks <- strsplit(s, "\n{2,}")[[1]]
  blocks <- vapply(blocks, function(b) {
    if (grepl("^\\s*(- |1\\. )", b) || grepl("^```", b)) trimws(b, "right")
    else .squash(b)
  }, "")
  paste(blocks[nzchar(trimws(blocks))], collapse = "\n\n")
}

.rd_section <- function(rd, tag) {
  for (el in rd) if (.rd_tag(el) == tag) return(el)
  NULL
}

# Markdown for one help page
rd_entry <- function(name, db = .rd_db()) {
  rd <- db[[paste0(name, ".Rd")]]
  title <- .squash(.rd_md(.rd_section(rd, "\\title")))
  desc  <- .para(.rd_md(.rd_section(rd, "\\description")))
  usage <- .rd_section(rd, "\\usage")
  usage <- paste(vapply(usage, function(e) .rd_md(e, code = TRUE), ""), collapse = "")
  usage <- gsub("^\n+|\n+$", "", usage)
  out <- c(sprintf("```{=latex}\n\\gmfun{%s()}{%s}\n```\n", gsub("_", "\\\\_", name),
                   gsub("([&%#_$])", "\\\\\\1", title)),
           desc, "", "```r", usage, "```", "")

  args <- .rd_section(rd, "\\arguments")
  if (!is.null(args)) {
    rows <- character(0)
    for (el in args) if (.rd_tag(el) == "\\item") {
      a <- .squash(.rd_md(el[[1]], code = TRUE))
      d <- .squash(.rd_md(el[[2]]))
      d <- gsub("\n\n", " ", d)
      d <- gsub("|", "\\|", d, fixed = TRUE)
      rows <- c(rows, sprintf("| `%s` | %s |", a, d))
    }
    out <- c(out, "**Arguments**", "",
             "| Argument | Description |",
             paste0("|:", strrep("-", 20), "|:", strrep("-", 70), "|"), rows, "")
  }
  det <- .rd_section(rd, "\\details")
  if (!is.null(det))
    out <- c(out, "**Details**", "", .para(.rd_md(det)), "")
  for (el in rd) if (.rd_tag(el) == "\\section") {
    out <- c(out, sprintf("**%s**", .squash(.rd_md(el[[1]]))), "",
             .para(.rd_md(el[[2]])), "")
  }
  val <- .rd_section(rd, "\\value")
  if (!is.null(val))
    out <- c(out, "**Value**", "", .para(.rd_md(val)), "")
  paste(out, collapse = "\n")
}

rd_entries <- function(names) {
  db <- .rd_db()
  cat(vapply(names, rd_entry, "", db = db), sep = "\n\n")
}
