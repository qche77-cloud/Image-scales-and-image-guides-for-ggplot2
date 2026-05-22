# Image scales for ggimageguide.

# ---------------------------------------------------------
# 1. Manual scale
# ---------------------------------------------------------
# This is like scale_colour_manual().
# The user provides image values directly.
scale_image_manual <- function(...,
                               values = NULL,
                               path = NULL,
                               guide = guide_image(),
                               limits = NULL,
                               na.value = NA_character_) {
  
  if (!is.null(path)) {
    available <- make_icon_values_from_path(path)
    
    return(
      scale_image_palette(
        folder = NULL,
        values = values,
        available = available,
        guide = guide,
        limits = limits,
        na.value = na.value,
        scale_name = "scale_image_manual()",
        ...
      )
    )
  }
  
  # New: support raster/image objects supplied as list
  if (is.list(values)) {
    original_names <- names(values)
    has_names <- !is.null(original_names) && any(nzchar(original_names))
    
    values <- vapply(values, image_object_to_path, character(1))
    
    if (has_names) {
      names(values) <- original_names
    } else {
      values <- unname(values)
    }
  }
  
  ggplot2::scale_discrete_manual(
    aesthetics = "image",
    values = values,
    ...,
    guide = guide,
    limits = limits,
    na.value = na.value
  )
}

# ---------------------------------------------------------
# 2. Palette-style discrete scale
# ---------------------------------------------------------
scale_image_discrete <- function(...,
                                 values = NULL,
                                 guide = guide_image(),
                                 limits = NULL,
                                 na.value = NA_character_) {
  available <- make_icon_values(
    folder = "default",
    files = c(
      "01_circle.png",
      "02_square.png",
      "03_triangle.png",
      "04_diamond.png",
      "05_star.png",
      "06_hexagon.png",
      "07_plus.png",
      "08_cross.png"
    )
  )

  scale_image_palette(
    folder = "default",
    ...,
    values = values,
    available = available,
    guide = guide,
    limits = limits,
    na.value = na.value,
    scale_name = "scale_image_discrete()"
  )
}

# ---------------------------------------------------------
# 3. Special palette-style image scales
# ---------------------------------------------------------

scale_image_pokemon <- function(...,
                                values = NULL,
                                guide = guide_image(),
                                limits = NULL,
                                na.value = NA_character_) {
  available <- make_icon_values(
    folder = "pokemon",
    files = c(
      "pikachu.png",
      "tauros.png"
    )
  )

  scale_image_palette(
    folder = "pokemon",
    ...,
    values = values,
    available = available,
    guide = guide,
    limits = limits,
    na.value = na.value,
    scale_name = "scale_image_pokemon()"
  )
}

scale_image_transport <- function(...,
                                  values = NULL,
                                  guide = guide_image(),
                                  limits = NULL,
                                  na.value = NA_character_) {
  available <- make_icon_values(
    folder = "transport",
    files = c(
      "bicycle.png",
      "train.png",
      "airplane.png",
      "car.png",
      "bus.png"
    )
  )

  scale_image_palette(
    folder = "transport",
    ...,
    values = values,
    available = available,
    guide = guide,
    limits = limits,
    na.value = na.value,
    scale_name = "scale_image_transport()"
  )
}

scale_image_weather <- function(...,
                                values = NULL,
                                guide = guide_image(),
                                limits = NULL,
                                na.value = NA_character_) {
  available <- make_icon_values(
    folder = "weather",
    files = c(
      "cloudy.png",
      "rainy.png",
      "snowflake.png",
      "sun.png",
      "thunder.png",
      "wind.png"
    )
  )

  scale_image_palette(
    folder = "weather",
    ...,
    values = values,
    available = available,
    guide = guide,
    limits = limits,
    na.value = na.value,
    scale_name = "scale_image_weather()"
  )
}

# ---------------------------------------------------------
# 4. User-supplied path helper
# ---------------------------------------------------------
# This helper lets users define their own palette-style image scales, e.g.
#
# scale_image_football <- function(..., values = NULL, guide = guide_image()) {
#   scale_image_from_path(
#     path = "my_football_icons",
#     values = values,
#     guide = guide,
#     ...
#   )
# }
scale_image_from_path <- function(path,
                                  ...,
                                  values = NULL,
                                  guide = guide_image(),
                                  limits = NULL,
                                  na.value = NA_character_) {
  available <- make_icon_values_from_path(path)

  scale_image_palette(
    folder = NULL,
    ...,
    values = values,
    available = available,
    guide = guide,
    limits = limits,
    na.value = na.value,
    scale_name = "scale_image_from_path()"
  )
}

# ---------------------------------------------------------
# 5. Identity scale
# ---------------------------------------------------------
# This is for data where the image column already stores file paths.
scale_image_identity <- function(...,
                                 guide = "none",
                                 breaks = waiver(),
                                 labels = waiver()) {
  ggplot2::scale_discrete_identity(
    aesthetics = "image",
    ...,
    guide = guide,
    breaks = breaks,
    labels = labels
  )
}
