# Image axis guide implementation for ggimageguide.
#
# This is a minimal prototype for discrete position scales such as
# scale_x_discrete() and scale_y_discrete().  It replaces ordinary axis labels
# with image icons, or with image icons plus text labels.


.ggig_absoluteGrob <- function(children, width, height) {
  if (exists("absoluteGrob", envir = asNamespace("ggplot2"), inherits = FALSE)) {
    fun <- get("absoluteGrob", envir = asNamespace("ggplot2"), inherits = FALSE)
    return(fun(children, width = width, height = height))
  }

  if (exists("absoluteGrob", envir = asNamespace("grid"), inherits = FALSE)) {
    fun <- get("absoluteGrob", envir = asNamespace("grid"), inherits = FALSE)
    return(fun(children, width = width, height = height))
  }

  grid::gTree(children = children)
}

# Draw a set of image-based axis labels.
.draw_axis_image_labels <- function(break_positions,
                                    break_labels,
                                    image_paths,
                                    is_vertical,
                                    params,
                                    elements) {
  n <- length(break_positions)

  if (n < 1) {
    return(grid::nullGrob())
  }

  # Fixed size used for measurement by GuideAxis$measure_grobs().
  # For horizontal axes this is the height of the label row.
  # For vertical axes this is the width of the label column.
  text_height <- if (isTRUE(params$show_text)) grid::unit(3.5, "mm") else grid::unit(0, "mm")
  text_width  <- if (isTRUE(params$show_text)) grid::unit(12, "mm") else grid::unit(0, "mm")

  item_height <- params$icon_height +
    if (isTRUE(params$show_text)) params$image_text_gap + text_height else grid::unit(0, "mm")

  item_width <- params$icon_width +
    if (isTRUE(params$show_text)) params$image_text_gap + text_width else grid::unit(0, "mm")

  children <- vector("list", n)

  for (i in seq_len(n)) {
    img_value <- if (is.list(image_paths)) {
      image_paths[[i]]
    } else {
      image_paths[i]
    }

    img <- read_image_grob(
      img_value,
      width = params$icon_width,
      height = params$icon_height
    )

    if (is_vertical) {
      # y-axis: place image and optional text side by side.
      if (isTRUE(params$show_text)) {
        img_vp <- grid::viewport(
          x = grid::unit(0, "npc"),
          y = grid::unit(0.5, "npc"),
          width = params$icon_width,
          height = params$icon_height,
          just = c("left", "center")
        )
        img$vp <- img_vp

        txt <- grid::textGrob(
          label = break_labels[i],
          x = params$icon_width + params$image_text_gap,
          y = grid::unit(0.5, "npc"),
          just = c("left", "center"),
          gp = grid::gpar(fontsize = params$text_size)
        )

        content <- grid::grobTree(img, txt)
      } else {
        content <- img
      }

      children[[i]] <- grid::grobTree(
        content,
        vp = grid::viewport(
          x = grid::unit(0.5, "npc"),
          y = grid::unit(break_positions[i], "native"),
          width = item_width,
          height = item_height,
          just = "center"
        )
      )
    } else {
      # x-axis: stack image above optional text.
      if (isTRUE(params$show_text)) {
        img$vp <- grid::viewport(
          x = grid::unit(0.5, "npc"),
          y = text_height + params$image_text_gap + params$icon_height / 2,
          width = params$icon_width,
          height = params$icon_height,
          just = "center"
        )

        txt <- grid::textGrob(
          label = break_labels[i],
          x = grid::unit(0.5, "npc"),
          y = grid::unit(0, "mm"),
          just = c("center", "bottom"),
          gp = grid::gpar(fontsize = params$text_size)
        )

        content <- grid::grobTree(img, txt)
      } else {
        content <- img
      }

      children[[i]] <- grid::grobTree(
        content,
        vp = grid::viewport(
          x = grid::unit(break_positions[i], "native"),
          y = grid::unit(0.5, "npc"),
          width = item_width,
          height = item_height,
          just = "center"
        )
      )
    }
  }

  if (is_vertical) {
     .ggig_absoluteGrob(
      do.call(grid::gList, children),
      width = item_width,
      height = grid::unit(1, "npc")
    )
  } else {
     .ggig_absoluteGrob(
      do.call(grid::gList, children),
      width = grid::unit(1, "npc"),
      height = item_height
    )
  }
}

GuideAxisImage <- ggplot2::ggproto(
  "GuideAxisImage", ggplot2::GuideAxis,

  params = c(
    ggplot2::GuideAxis$params,
    list(
      images = NULL,
      show_text = FALSE,
      icon_width = grid::unit(5.5, "mm"),
      icon_height = grid::unit(5.5, "mm"),
      image_text_gap = grid::unit(1.2, "mm"),
      text_size = 8
    )
  ),

  build_labels = function(key, elements, params) {
    # Keep major breaks only when minor ticks are present.
    if (".type" %in% names(key)) {
      key <- key[key$.type == "major", , drop = FALSE]
    }

    n_labels <- nrow(key)

    if (n_labels < 1) {
      return(list(grid::nullGrob()))
    }

    break_labels <- as.character(key$.label)
    break_values <- if (".value" %in% names(key)) key$.value else break_labels
    break_positions <- key[[params$aes]]

    image_paths <- lookup_values(params$images, break_values, n_labels)

    # If image names match labels rather than values, try labels as fallback.
    missing <- is.na(image_paths) | !nzchar(image_paths)
    if (any(missing) && !is.null(params$images) && !is.null(names(params$images))) {
      by_label <- lookup_values(params$images, break_labels, n_labels)
      image_paths[missing] <- by_label[missing]
    }

    # Also support unnamed images by order.
    if (is.null(params$images)) {
      image_paths <- rep(NA_character_, n_labels)
    }

    dodge_pos <- rep(seq_len(params$n.dodge %||% 1), length.out = n_labels)
    dodge_indices <- unname(split(seq_len(n_labels), dodge_pos))

    lapply(dodge_indices, function(indices) {
      .draw_axis_image_labels(
        break_positions = break_positions[indices],
        break_labels = break_labels[indices],
        image_paths = image_paths[indices],
        is_vertical = params$vertical,
        params = params,
        elements = elements
      )
    })
  }
)

# Image axis guide
#
# A minimal axis guide for discrete position scales that displays icons in
# place of ordinary axis tick labels. It is intended for use with
# scale_x_discrete() and scale_y_discrete().

guide_axis_image <- function(images = NULL,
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
                             position = ggplot2::waiver()) {
  ggplot2::new_guide(
    title = title,
    theme = theme,
    check.overlap = check.overlap,
    angle = angle,
    n.dodge = n.dodge,
    minor.ticks = minor.ticks,
    cap = cap,
    order = order,
    position = position,
    images = images,
    show_text = show_text,
    icon_width = icon_width,
    icon_height = icon_height,
    image_text_gap = image_text_gap,
    text_size = text_size,
    available_aes = c("x", "y"),
    name = "axis_image",
    super = GuideAxisImage
  )
}
