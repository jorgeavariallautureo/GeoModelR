# Build the BioContinuum User Manual (PDF).
#
# Run from the manual/ folder of the repository:
#   Rscript build_manual.R
# or, in RStudio with the BioContinuum project open:
#   setwd("manual"); source("build_manual.R")
#
# The manual documents the INSTALLED BioContinuum, so install the version in this
# repository first (devtools::install() from the project root).
# The first build downloads palaeomaps from the GPlates Web Service and takes
# about 15-20 minutes; later builds reuse the downloads stored in _build/.
# Delete the _build/ folder to start from scratch.

desc_file <- file.path("..", "DESCRIPTION")
if (!file.exists("BioContinuum_manual.Rmd") || !file.exists(desc_file))
  stop("Run this script from the manual/ folder of the BioContinuum repository.")

repo_version <- unname(read.dcf(desc_file, fields = "Version")[1, 1])
installed    <- tryCatch(as.character(utils::packageVersion("BioContinuum")),
                         error = function(e) "not installed")
if (!identical(installed, repo_version))
  stop(sprintf(paste0("BioContinuum %s is installed, but this repository is version %s. ",
                      "Install it first with devtools::install()."),
               installed, repo_version))

rmarkdown::render("BioContinuum_manual.Rmd",
                  output_file = "BioContinuum_manual.pdf",
                  envir = new.env())
message("Done: ", normalizePath("BioContinuum_manual.pdf"))
