# How to build/check this package in RStudio

1. Open the parent folder of `ggimageguide/` in RStudio, or set your working directory to the parent folder.
2. Copy your existing `icons/` folders into `ggimageguide/inst/icons/`.
3. Load the package in development mode:

```r
install.packages(c(
  "pkgload", "ggplot2", "gtable", "png", "ggimage",
  "dplyr", "scales", "rmarkdown", "pkgbuild"
))

pkgload::load_all("ggimageguide")
```

4. Test the examples:

```r
rmarkdown::render("ggimageguide/inst/examples/tests.Rmd")
rmarkdown::render("ggimageguide/inst/examples/test_version1.Rmd.Rmd")
```

5. Check and build the package:

```r
devtools::check("ggimageguide")
pkgbuild::build("ggimageguide")
```

If you want to install it locally:

```r
install.packages("ggimageguide_0.0.1.tar.gz", repos = NULL, type = "source")
library(ggimageguide)
```

Note: this scaffold includes a hand-written `NAMESPACE` and a minimal Rd file. Do not run `devtools::document()` unless you first add roxygen comments; otherwise roxygen may overwrite the `NAMESPACE`.
