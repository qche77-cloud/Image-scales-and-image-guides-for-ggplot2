# ggimageguide

Experimental ggplot2 extension for image aesthetics, image legends, and image-based axis guides.

## Package contents

The packaged version currently contains:

- `R/`: the main implementation, including image scales, image guides, palettes, and helper functions.
- `man/`: documentation files for the exported functions.
- `inst/icons/`: image files used by the default and special image scales.
- `inst/examples/`: example R Markdown files for testing the current implementation.
- `README.md`: basic instructions for loading, testing, and installing the package.

The main reusable functions are exported through the package namespace, so after installation or `pkgload::load_all()`, users can call functions such as `guide_image()`, `guide_axis_image()`, `scale_image_manual()`, `scale_image_discrete()`, and `scale_image_identity()` directly.

## Development use

From the parent folder:

```r
install.packages(c(
  "pkgload", "ggplot2", "gtable", "png", "ggimage",
  "dplyr", "scales", "rmarkdown"
))

pkgload::load_all("ggimageguide")
```

Then run the example document:

```r
rmarkdown::render("ggimageguide/inst/examples/tests.Rmd")
```

## Installation from source

After building the package, install the source package with:

```r
install.packages("ggimageguide_0.0.1.tar.gz", repos = NULL, type = "source")
library(ggimageguide)
```

## Icons

Copy your PNG files into `inst/icons/` before installing/building the package. The expected structure is:

```text
inst/icons/default/
inst/icons/am/
inst/icons/animal/
inst/icons/pokemon/
inst/icons/transport/
inst/icons/weather/
```

After installation, package icons are found by `icon_path()`, which uses `system.file()` internally and falls back to a local `icons/` folder for Rmd testing.

For palette-style image scales, `values` can be supplied as image paths, numeric positions, or icon names. For example:

```r
scale_image_discrete(values = c("0" = 5, "1" = 2))
scale_image_discrete(values = c("0" = "triangle", "1" = "circle"))
scale_image_transport(values = c("car" = "car", "train" = "train"))
```

## Main functions

- `guide_image()`
- `guide_axis_image()`
- `scale_image_manual()`
- `scale_image_discrete()`
- `scale_image_identity()`
- `scale_image_pokemon()`
- `scale_image_transport()`
- `scale_image_weather()`

## Example

```r
library(ggplot2)
library(ggimage)
library(ggimageguide)

df <- mtcars
df$am <- factor(df$am)

am_icons <- c(
  "0" = icon_path("am", "auto.png"),
  "1" = icon_path("am", "manual.png")
)

am_labels <- c("0" = "Automatic", "1" = "Manual")

ggplot(df, aes(disp, mpg)) +
  geom_image(aes(image = am), size = 0.06) +
  scale_image_manual(
    values = am_icons,
    labels = am_labels,
    name = "Transmission",
    guide = guide_image(position = "bottom")
  ) +
  theme_minimal()
```

Image-based axis guide example:

```r
ggplot(df, aes(x = am)) +
  geom_bar() +
  scale_x_discrete(
    labels = am_labels,
    guide = guide_axis_image(images = am_icons, show_text = TRUE)
  ) +
  theme_minimal()
```

```r
scale_image_manual(path = "my_directory_of_images")
scale_image_manual(path = "my_directory_of_images", values = c(2, 1))
scale_image_from_path(path = "my_directory_of_images")
```

```r
img <- png::readPNG("carrot.png")
scale_image_manual(values = list("0" = img))
```

## Current status

The package has been built as `ggimageguide_0.0.1.tar.gz`.

The previous package check result was:

```text
0 errors | 0 warnings | 1 note
```

After adding new functions, rerun `devtools::check()` and `pkgbuild::build()` before sending the updated package.
