# Utility and palette helper functions for ggimageguide.

# ---------------------------------------------------------
# Safe image utilities
# ---------------------------------------------------------

image_size_from_width <- function(img, width = unit(5.5, "mm")) {
  h_px <- dim(img)[1]
  w_px <- dim(img)[2]
  ratio <- h_px / w_px

  list(
    width = width,
    height = width * ratio
  )
}

make_icon_values_from_path <- function(path,
                                       pattern = "\\.(png|jpg|jpeg|gif)$",
                                       full.names = TRUE) {
  if (is.null(path) || length(path) != 1 || !nzchar(path)) {
    stop("path must be a single non-empty directory path.", call. = FALSE)
  }
  
  if (!dir.exists(path)) {
    stop("Image palette folder not found: ", path, call. = FALSE)
  }
  
  paths <- list.files(
    path = path,
    pattern = pattern,
    full.names = full.names,
    ignore.case = TRUE
  )
  
  paths <- sort(paths)
  
  if (length(paths) == 0) {
    stop("No image files found in image palette folder: ", path, call. = FALSE)
  }
  
  names(paths) <- icon_name_from_file(paths)
  paths
}

read_image_grob <- function(x,
                            width = unit(5.5, "mm"),
                            height = NULL) {
  if (is.null(x) || length(x) == 0) {
    return(nullGrob())
  }

  if (is.character(x) && length(x) == 1) {
    if (is.na(x) || !nzchar(x) || !file.exists(x)) {
      return(nullGrob())
    }

    img <- png::readPNG(x)
  } else if (is.array(x) || inherits(x, "raster") || inherits(x, "nativeRaster")) {
    img <- x
  } else {
    return(nullGrob())
  }

  if (is.null(height)) {
    if (is.array(img) && length(dim(img)) >= 2) {
      sz <- image_size_from_width(img, width = width)
      width <- sz$width
      height <- sz$height
    } else {
      height <- width
    }
  }

  rasterGrob(
    image = img,
    x = 0.5,
    y = 0.5,
    width = width,
    height = height,
    just = "center",
    interpolate = TRUE
  )
}

image_object_to_path <- function(x) {
  if (is.character(x) && length(x) == 1 && file.exists(x)) {
    return(x)
  }
  
  if (is.array(x)) {
    tmp <- tempfile(fileext = ".png")
    png::writePNG(x, tmp)
    return(tmp)
  }
  
  stop("List values must contain image file paths or image arrays from png::readPNG().",
       call. = FALSE)
}

icon_path <- function(...) {
  # When installed as a package, icons under inst/icons/ are found by system.file().
  pkg_path <- system.file("icons", ..., package = "ggimageguide")

  if (nzchar(pkg_path) && file.exists(pkg_path)) {
    return(pkg_path)
  }

  # Fallback for development inside the package source folder.
  dev_path <- file.path("inst", "icons", ...)
  if (file.exists(dev_path)) {
    return(dev_path)
  }

  # Fallback for Rmd testing from a folder that has a local icons/ directory.
  file.path("icons", ...)
}

# ---------------------------------------------------------
# Palette helpers
# ---------------------------------------------------------

default_image_palette <- function(path = "icons/default",
                                  pattern = "\\.png$",
                                  full.names = TRUE) {
  imgs <- list.files(
    path = path,
    pattern = pattern,
    full.names = full.names
  )

  imgs <- sort(imgs)

  if (length(imgs) == 0) {
    stop("No PNG files found in the image palette folder.")
  }

  imgs
}

image_pal <- function(values) {
  force(values)

  function(n) {
    if (n > length(values)) {
      stop(
        paste0(
          "Not enough images for this image scale: need ", n,
          " but only found ", length(values), "."
        )
      )
    }

    # Palette-style scale:
    # ignore names and assign images by discrete scale order.
    unname(values[seq_len(n)])
  }
}

# ---------------------------------------------------------
# Icon palette lookup helpers
# ---------------------------------------------------------

icon_dir <- function(...) {
  # Installed package location: files under inst/icons/ become icons/.
  pkg_dir <- system.file("icons", ..., package = "ggimageguide")
  if (nzchar(pkg_dir) && dir.exists(pkg_dir)) {
    return(pkg_dir)
  }

  # Development package source location.
  dev_dir <- file.path("inst", "icons", ...)
  if (dir.exists(dev_dir)) {
    return(dev_dir)
  }

  # Rmd/testing fallback location.
  local_dir <- file.path("icons", ...)
  if (dir.exists(local_dir)) {
    return(local_dir)
  }

  pkg_dir
}

icon_name_from_file <- function(file) {
  name <- tools::file_path_sans_ext(basename(file))
  # 01_circle.png -> circle; 02-square.png -> square
  sub("^[0-9]+[_-]", "", name)
}

make_icon_values <- function(folder, files = NULL) {
  if (is.null(files)) {
    dir <- icon_dir(folder)

    if (!nzchar(dir) || !dir.exists(dir)) {
      stop("Icon folder not found: ", folder, call. = FALSE)
    }

    paths <- list.files(
      path = dir,
      pattern = "\\.png$",
      full.names = TRUE
    )

    paths <- sort(paths)
  } else {
    paths <- vapply(
      files,
      function(file) icon_path(folder, file),
      character(1)
    )
  }

  if (length(paths) == 0) {
    stop("No PNG files found for icon folder: ", folder, call. = FALSE)
  }

  names(paths) <- icon_name_from_file(paths)
  paths
}

resolve_image_values <- function(values = NULL,
                                 available,
                                 scale_name = "image scale") {
  if (is.null(values)) {
    return(unname(available))
  }

  original_names <- names(values)
  has_names <- !is.null(original_names) && any(nzchar(original_names))

  # Raster/image objects can be supplied as a list.
  # Example: values = list("0" = png::readPNG("a.png"), "1" = png::readPNG("b.png"))
  if (is.list(values)) {
    resolved <- vapply(values, image_object_to_path, character(1))
    
    if (has_names) {
      names(resolved) <- original_names
    } else {
      resolved <- unname(resolved)
    }
    
    return(resolved)
  }

  # Numeric values select icons by position.
  # Example: values = c("0" = 5, "1" = 2)
  if (is.numeric(values)) {
    if (any(is.na(values))) {
      stop(scale_name, ": numeric values cannot contain NA.", call. = FALSE)
    }

    if (any(values != as.integer(values))) {
      stop(scale_name, ": numeric values must be whole-number icon positions.", call. = FALSE)
    }

    if (any(values < 1 | values > length(available))) {
      stop(
        scale_name,
        ": numeric values must be between 1 and ",
        length(available),
        ".",
        call. = FALSE
      )
    }

    resolved <- available[as.integer(values)]

    if (has_names) {
      names(resolved) <- original_names
    } else {
      resolved <- unname(resolved)
    }

    return(resolved)
  }

  # Character values can be icon names or explicit file paths.
  # Example: values = c("0" = "triangle", "1" = "circle")
  if (is.character(values)) {
    values_chr <- as.character(values)

    # Match against available icon names.
    if (all(values_chr %in% names(available))) {
      resolved <- available[values_chr]

      if (has_names) {
        names(resolved) <- original_names
      } else {
        resolved <- unname(resolved)
      }

      return(resolved)
    }

    # Or allow explicit file paths for backwards compatibility.
    if (all(file.exists(values_chr))) {
      resolved <- values_chr

      if (has_names) {
        names(resolved) <- original_names
      } else {
        resolved <- unname(resolved)
      }

      return(resolved)
    }

    unknown <- values_chr[!values_chr %in% names(available) & !file.exists(values_chr)]

    stop(
      scale_name,
      ": values must be numeric icon positions, available icon names, or valid file paths.\n",
      "Unknown values: ", paste(unique(unknown), collapse = ", "), "\n",
      "Available icon names: ", paste(names(available), collapse = ", "),
      call. = FALSE
    )
  }

  stop(scale_name, ": values must be NULL, numeric, character, or list.", call. = FALSE)
}

scale_image_palette <- function(folder,
                                ...,
                                values = NULL,
                                available = NULL,
                                guide = guide_image(),
                                limits = NULL,
                                na.value = NA_character_,
                                scale_name = "scale_image_palette()") {
  if (is.null(available)) {
    available <- make_icon_values(folder)
  }

  values_was_named <- !is.null(values) &&
    !is.null(names(values)) &&
    any(nzchar(names(values)))

  values <- resolve_image_values(
    values = values,
    available = available,
    scale_name = scale_name
  )

  # Named values behave like scale_colour_manual(values = c("a" = ...)).
  if (is.null(limits) && values_was_named) {
    limits <- names(values)
  }

  ggplot2::discrete_scale(
    aesthetics = "image",
    palette = image_pal(values),
    limits = limits,
    na.value = na.value,
    guide = guide,
    ...
  )
}

# ---------------------------------------------------------
# Guide helper functions
# ---------------------------------------------------------

`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

is_non_missing_value <- function(x) {
  if (is.null(x) || length(x) == 0) {
    return(FALSE)
  }

  x <- as.character(x[1])
  !is.na(x) && nzchar(x)
}

has_key_value <- function(key, aes) {
  aes %in% names(key) && any(vapply(key[[aes]], is_non_missing_value, logical(1)))
}

build_point_symbol <- function(col,
                               size = unit(2.2, "mm")) {
  if (is.na(col) || !nzchar(col)) {
    return(nullGrob())
  }

  pointsGrob(
    x = 0.5,
    y = 0.5,
    pch = 19,
    size = size,
    gp = gpar(col = col, fill = col)
  )
}

build_colour_swatch <- function(col,
                                width = unit(2.2, "mm"),
                                height = unit(2.2, "mm")) {
  if (is.na(col) || !nzchar(col)) {
    return(nullGrob())
  }

  rectGrob(
    x = 0.5,
    y = 0.5,
    width = width,
    height = height,
    gp = gpar(fill = col, col = col, lwd = 0.8)
  )
}

lookup_values <- function(values, key_values, n) {
  if (is.null(values)) {
    return(rep(NA_character_, n))
  }

  if (!is.null(names(values)) && any(nzchar(names(values)))) {
    out <- values[as.character(key_values)]
  } else {
    out <- values[seq_len(n)]
  }

  if (is.list(out)) {
    return(unname(out))
  }

  unname(out)
}

infer_key_values <- function(key) {
  n <- nrow(key)

  # First choice: ggplot2 guide key value if available.
  if (".value" %in% names(key)) {
    return(key$.value)
  }

  if ("value" %in% names(key)) {
    return(key$value)
  }

  # Fall back to labels if available.
  if (".label" %in% names(key)) {
    return(key$.label)
  }

  if ("label" %in% names(key)) {
    return(key$label)
  }

  seq_len(n)
}

is_missing_image_value <- function(x) {
  if (is.null(x) || length(x) == 0) {
    return(TRUE)
  }
  
  # Raster/image objects are valid image values.
  # They must return one TRUE/FALSE value, not one value per pixel.
  if (is.array(x) || inherits(x, "raster") || inherits(x, "nativeRaster")) {
    return(FALSE)
  }
  
  if (is.list(x)) {
    return(vapply(x, is_missing_image_value, logical(1)))
  }
  
  if (is.character(x)) {
    return(is.na(x) | !nzchar(x))
  }
  
  FALSE
}

normalize_guide_key <- function(key, params) {
  n <- nrow(key)

  if (!".value" %in% names(key)) {
    key$.value <- infer_key_values(key)
  }

  if (!".label" %in% names(key)) {
    if ("label" %in% names(key)) {
      key$.label <- key$label
    } else {
      key$.label <- as.character(key$.value)
    }
  }

  # For image scales, key$image should already exist.
  # For colour/fill scales, key$image does not exist, so guide_image(images = ...)
  # supplies the image paths. Colour/fill values are NOT supplied manually here;
  # they should come from the trained ggplot2 key.
  if (!"image" %in% names(key)) {
    key$image <- lookup_values(params$images, key$.value, n)
  } else {
    missing_image <- is_missing_image_value(key$image)

    if (any(missing_image) && !is.null(params$images)) {
      replacement <- lookup_values(params$images, key$.value, n)

      if (is.list(key$image) || is.list(replacement)) {
        key$image[missing_image] <- replacement[missing_image]
      } else {
        key$image[missing_image] <- replacement[missing_image]
      }
    }
  }

  if (!"colour" %in% names(key)) {
    key$colour <- NA_character_
  }

  if (!"fill" %in% names(key)) {
    key$fill <- NA_character_
  }

  key
}

get_key_colour <- function(key_row) {
  if ("fill" %in% names(key_row) && is_non_missing_value(key_row$fill)) {
    return(key_row$fill)
  }

  if ("colour" %in% names(key_row) && is_non_missing_value(key_row$colour)) {
    return(key_row$colour)
  }

  NA_character_
}

# Infer the colour/fill symbol from the trained guide key.
# This keeps the user-facing API simple:
#   fill scale   -> swatch
#   colour scale -> point
#   image scale  -> no extra colour symbol
#
# We deliberately do NOT call geom$draw_key() here. Some draw_key functions
# such as draw_key_rect() are designed to fill their whole legend viewport,
# which can create very wide rectangles inside this custom gtable layout.
infer_symbol_type <- function(key_row) {
  if ("fill" %in% names(key_row) && is_non_missing_value(key_row$fill)) {
    return("swatch")
  }

  if ("colour" %in% names(key_row) && is_non_missing_value(key_row$colour)) {
    return("point")
  }

  "none"
}

build_symbol_grob <- function(key_row, params) {
  col <- get_key_colour(key_row)
  symbol_type <- infer_symbol_type(key_row)

  switch(
    symbol_type,
    "point" = build_point_symbol(
      col,
      size = params$symbol_size
    ),
    "swatch" = build_colour_swatch(
      col,
      width = params$swatch_width,
      height = params$swatch_height
    ),
    "none" = nullGrob(),
    nullGrob()
  )
}

build_image_label_row <- function(key, params, elements) {
  key <- normalize_guide_key(key, params)
  labels <- key$.label

  fontsize <- if (is.null(elements$text$size)) 11 else elements$text$size
  txt_col  <- if (is.null(elements$text$colour)) "black" else elements$text$colour

  items <- lapply(seq_len(nrow(key)), function(i) {
    key_row <- key[i, , drop = FALSE]

    img_value <- if (is.list(key$image)) {
      key$image[[i]]
    } else {
      key$image[i]
    }

    icon_grob <- read_image_grob(
      img_value,
      width = params$icon_width,
      height = params$icon_height
    )
  
    symbol_grob <- build_symbol_grob(key_row, params)
  
    text_grob <- if (isTRUE(params$show_text)) {
      textGrob(
        label = labels[i],
        x = 0,
        y = 0.5,
        just = c("left", "center"),
        gp = gpar(fontsize = fontsize, col = txt_col)
      )
    } else {
      nullGrob()
    }
  
    list(
      symbol = symbol_grob,
      icon   = icon_grob,
      text   = text_grob,
      symbol_w = grobWidth(symbol_grob),
      icon_w   = params$icon_width,
      text_w   = grobWidth(text_grob),
      h = unit.pmax(
        params$icon_height,
        grobHeight(text_grob),
        grobHeight(symbol_grob),
        params$symbol_size,
        params$swatch_height
      )
    )
  })

  # -------------------------------------------------------
  # Vertical layout: useful for position = "left" / "right"
  # -------------------------------------------------------
  if (identical(params$direction, "vertical")) {
    symbol_w <- do.call(unit.pmax, lapply(items, `[[`, "symbol_w"))
    icon_w   <- do.call(unit.pmax, lapply(items, `[[`, "icon_w"))
    text_w   <- do.call(unit.pmax, lapply(items, `[[`, "text_w"))

    heights <- list()

    for (i in seq_along(items)) {
      heights[[length(heights) + 1]] <- items[[i]]$h

      if (i < length(items)) {
        heights[[length(heights) + 1]] <- params$row_gap
      }
    }

    gt <- gtable(
      widths = unit.c(
        symbol_w,
        params$symbol_image_gap,
        icon_w,
        params$image_text_gap,
        text_w
      ),
      heights = do.call(unit.c, heights)
    )

    row_index <- 1

    for (i in seq_along(items)) {
      gt <- gtable_add_grob(
        gt,
        items[[i]]$symbol,
        t = row_index,
        l = 1,
        clip = "off"
      )

      gt <- gtable_add_grob(
        gt,
        items[[i]]$icon,
        t = row_index,
        l = 3,
        clip = "off"
      )

      gt <- gtable_add_grob(
        gt,
        items[[i]]$text,
        t = row_index,
        l = 5,
        clip = "off"
      )

      row_index <- row_index + 2
    }

    return(gt)
  }

  # -------------------------------------------------------
  # Horizontal layout: useful for position = "top" / "bottom"
  # -------------------------------------------------------
  row_h <- do.call(unit.pmax, lapply(items, `[[`, "h"))

  widths <- list()

  for (i in seq_along(items)) {
    widths[[length(widths) + 1]] <- items[[i]]$symbol_w
    widths[[length(widths) + 1]] <- params$symbol_image_gap
    widths[[length(widths) + 1]] <- items[[i]]$icon_w
    widths[[length(widths) + 1]] <- params$image_text_gap
    widths[[length(widths) + 1]] <- items[[i]]$text_w

    if (i < length(items)) {
      widths[[length(widths) + 1]] <- params$item_gap
    }
  }

  gt <- gtable(
    widths = do.call(unit.c, widths),
    heights = unit.c(row_h)
  )

  col_index <- 1

  for (i in seq_along(items)) {
    gt <- gtable_add_grob(
      gt,
      items[[i]]$symbol,
      t = 1,
      l = col_index,
      clip = "off"
    )

    gt <- gtable_add_grob(
      gt,
      items[[i]]$icon,
      t = 1,
      l = col_index + 2,
      clip = "off"
    )

    gt <- gtable_add_grob(
      gt,
      items[[i]]$text,
      t = 1,
      l = col_index + 4,
      clip = "off"
    )

    if (i < length(items)) {
      col_index <- col_index + 6
    } else {
      col_index <- col_index + 5
    }
  }

  gt
}
