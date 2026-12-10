# BioContinuum User Manual: source

This folder holds the source of the BioContinuum User Manual, a guide with worked
examples for every exported function. It is written in R Markdown and built
into a PDF. It is not part of the installed package (the folder is listed in
`.Rbuildignore`).

Every chunk of code in the manual is run when it is built, so every printed
output and figure comes from the code shown. The function reference (Chapter 9)
is generated from the package's help pages, so it always matches the installed
version.

## Contents

| Path | What it is |
|:-----|:-----------|
| `BioContinuum_manual.Rmd` | Main file: settings, title page, and the list of chapters |
| `chapters/*.Rmd` | One file per chapter |
| `R/manual_setup.R` | Output boxes, figure style, and the generator of the function reference |
| `tex/preamble.tex` | Page layout, fonts and colours (standard LaTeX packages only) |
| `filters/callouts.lua` | Turns `::: {.note}`, `::: {.tip}` and `::: {.important}` blocks into coloured boxes |
| `build_manual.R` | Builds the PDF |

## Building the PDF

You need:

- the BioContinuum version in this repository, installed (`devtools::install()` from the project root);
- the R packages `rmarkdown`, `bookdown`, `knitr`, `ggtree` (Bioconductor),
  `deeptime`, `patchwork`, `ggdensity`, `geojsonsf`, `httr2`, `ragg`, `scales`,
  `rnaturalearth` and `rnaturalearthdata`;
- LaTeX, for example TinyTeX (`tinytex::install_tinytex()`). TinyTeX installs
  any missing LaTeX packages by itself during the first build;
- an internet connection (GPlates Web Service).

Then, from the `manual/` folder:

```
Rscript build_manual.R
```

or, in RStudio with the BioContinuum project open:

```r
setwd("manual"); source("build_manual.R"); setwd("..")
```

The script stops if the installed BioContinuum is not the version in this
repository. The result is `manual/BioContinuum_manual.pdf`.

The first build downloads palaeomaps and runs the plate-frame reconstruction
from the GPlates Web Service and takes about 15 to 20 minutes. Those downloads
are cached in `_build/cache/`, so later builds take a few minutes. Delete the
`_build/` folder to start from scratch. Everything the examples write goes to
`_build/work/`, which is emptied at the start of every build.

`_build/`, the PDF and the other build products are listed in
`manual/.gitignore`, so they are not committed.

## Changing the manual

Edit the chapter files in `chapters/` and build again. Chunks with
`eval = FALSE` are shown but not run; all others run. Text that quotes a
number from the output (for example a node age) is written as inline R code,
so it stays correct when the data or the package change.
