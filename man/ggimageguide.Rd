\name{ggimageguide}
\alias{ggimageguide}
\alias{guide_image}
\alias{guide_axis_image}
\alias{scale_image_manual}
\alias{scale_image_discrete}
\alias{scale_image_identity}
\alias{scale_image_pokemon}
\alias{scale_image_transport}
\alias{scale_image_weather}
\alias{icon_path}
\alias{default_image_palette}
\alias{image_pal}
\alias{scale_image_from_path}
\title{Image scales and image guides for ggplot2}
\description{
Experimental ggplot2 extension for mapping discrete data values to images and drawing image-based guides.
}
\usage{
guide_image(
  images = NULL,
  position = "bottom",
  direction = NULL,
  icon_width = unit(5.5, "mm"),
  icon_height = unit(5.5, "mm"),
  show_text = TRUE,
  symbol_size = unit(2.2, "mm"),
  swatch_width = unit(2.2, "mm"),
  swatch_height = unit(2.2, "mm"),
  symbol_image_gap = unit(2.5, "mm"),
  image_text_gap = unit(2.5, "mm"),
  item_gap = unit(5, "mm"),
  row_gap = unit(3, "mm"),
  guide_width = unit(28, "mm")
)

guide_axis_image(
  images = NULL,
  show_text = FALSE,
  icon_width = grid::unit(5.5, "mm"),
  icon_height = grid::unit(5.5, "mm"),
  image_text_gap = grid::unit(1.2, "mm"),
  text_size = 8,
  title = ggplot2::waiver(),
  theme = NULL,
  check.overlap = FALSE,
  angle = ggplot2::waiver(),
  n.dodge = 1,
  minor.ticks = FALSE,
  cap = "none",
  order = 0,
  position = ggplot2::waiver()
)

scale_image_manual(
  ...,
  values = NULL,
  path = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_from_path(
  path,
  ...,
  values = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_discrete(
  ...,
  values = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_pokemon(
  ...,
  values = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_transport(
  ...,
  values = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_weather(
  ...,
  values = NULL,
  guide = guide_image(),
  limits = NULL,
  na.value = NA_character_
)

scale_image_identity(
  ...,
  guide = "none",
  breaks = waiver(),
  labels = waiver()
)
}
\arguments{
\item{images}{A named character vector of image file paths. For \code{guide_image()}, images are used in the legend. For \code{guide_axis_image()}, images are used as axis tick labels.}
\item{position}{Guide position. For \code{guide_image()}, common values are \code{"bottom"}, \code{"right"}, \code{"top"}, or \code{"left"}. For \code{guide_axis_image()}, the position is normally supplied by the position scale.}
\item{direction}{Guide direction. If \code{NULL}, the direction is inferred from the position.}
\item{icon_width, icon_height}{Width and height of each image icon.}
\item{show_text}{Whether to display text labels together with image icons.}
\item{symbol_size}{Size of point-like colour symbols in \code{guide_image()}.}
\item{swatch_width, swatch_height}{Width and height of fill swatches in \code{guide_image()}.}
\item{symbol_image_gap}{Gap between the colour/fill symbol and the image icon.}
\item{image_text_gap}{Gap between the image icon and the text label.}
\item{item_gap}{Gap between guide items.}
\item{row_gap}{Gap between guide rows.}
\item{guide_width}{Approximate guide width used for legend layout.}
\item{text_size}{Text size used by \code{guide_axis_image()} when \code{show_text = TRUE}.}
\item{title, theme, check.overlap, angle, n.dodge, minor.ticks, cap, order}{Axis-guide parameters passed to the underlying ggplot2 guide system by \code{guide_axis_image()}.}
\item{guide}{Guide used for the scale.}
\item{limits}{Optional scale limits.}
\item{na.value}{Image value used for missing values.}
\item{breaks}{Breaks used by the identity image scale.}
\item{labels}{Labels used by the image scale.}
\item{...}{Additional arguments passed to the underlying ggplot2 scale.}
\item{values}{
A vector or list used to select images. Values may be image file paths,
numeric positions in a palette, inferred icon names, or raster/image objects
such as those returned by \code{png::readPNG()}. Named values are matched to
data values, while unnamed values are used in scale order.
}

\item{path}{
A directory containing image files to use as an image palette. Files are sorted
before being used, so numeric values such as \code{values = c(2, 1)} select
images by their position in the sorted file list. When character values are
used with \code{path}, icon names are inferred from file names.
}
}
\details{
This is an experimental package prototype. Copy PNG icons into
\code{inst/icons/} before installing or building the package.

When \code{path} is supplied, image names are inferred from file names by
removing the file extension and an optional numeric prefix followed by
\code{_} or \code{-}. For example, \code{01_carrot.png} becomes
\code{carrot}. These inferred names can then be used in \code{values}, such as
\code{values = c("0" = "carrot", "1" = "pepper")}.

If a supplied name does not match an available icon name, the error message
lists the available names.

\code{guide_image()} is a legend guide for image, colour, and fill scales.
\code{guide_axis_image()} is an experimental axis guide for discrete position
scales such as \code{scale_x_discrete()} and \code{scale_y_discrete()}.
}

\examples{
\dontrun{
library(ggplot2)
library(ggimage)
library(ggimageguide)

am_icons <- c(
  "0" = icon_path("am", "auto.png"),
  "1" = icon_path("am", "manual.png")
)

am_labels <- c("0" = "Automatic", "1" = "Manual")

ggplot(mtcars, aes(disp, mpg)) +
  geom_image(aes(image = factor(am)), size = 0.06) +
  scale_image_manual(values = am_icons, guide = guide_image())

ggplot(transform(mtcars, am = factor(am)), aes(x = am)) +
  geom_bar() +
  scale_x_discrete(
    labels = am_labels,
    guide = guide_axis_image(images = am_icons, show_text = TRUE)
  )

ggplot(transform(mtcars, am = factor(am)), aes(disp, mpg)) +
  geom_image(aes(image = am), size = 0.06) +
  scale_image_manual(
    path = vegetable_path,
    values = c(2, 1)
  )

vegetable_path <- icon_path("vegetable")

ggplot(transform(mtcars, am = factor(am)), aes(disp, mpg)) +
  geom_image(aes(image = am), size = 0.06) +
  scale_image_manual(
    path = vegetable_path,
    values = c("0" = "carrot", "1" = "pepper")
  )
}
}
