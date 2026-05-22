# Image guide implementation for ggimageguide.

GuideImage <- ggproto(
  "GuideImage", Guide,

  available_aes = c("image", "colour", "fill"),

  elements = list(
    title  = "legend.title",
    text   = "legend.text",
    margin = "legend.margin"
  ),

  params = c(
    Guide$params,
    list(
      images = NULL,
      direction = "horizontal",

      icon_width = unit(5.5, "mm"),
      icon_height = unit(5.5, "mm"),

      show_text = TRUE,

      # Fixed-size symbols used by guide_image().
      # The symbol type is inferred from the trained key:
      # fill -> swatch, colour -> point, image-only -> none.
      symbol_size = unit(2.2, "mm"),
      swatch_width = unit(2.2, "mm"),
      swatch_height = unit(2.2, "mm"),

      # Make colour/image gap and image/label gap visually consistent.
      symbol_image_gap = unit(2.5, "mm"),
      image_text_gap = unit(2.5, "mm"),

      item_gap = unit(5.0, "mm"),
      row_gap = unit(3.0, "mm"),

      guide_width = unit(28, "mm")
    )
  ),

  extract_params = function(scale, params, ...) {
    params$title <- scale$name
    params$aesthetic <- scale$aesthetics[1]
    params
  },

  build_labels = function(key, elements, params) {
    build_image_label_row(key, params, elements)
  },

  assemble_drawing = function(self, grobs, layout, sizes, params, elements) {
    labels_gt <- gtable::as.gtable(grobs$labels)
    out <- labels_gt

    title_text <- params$title

    if (!is.null(title_text) &&
        !identical(title_text, waiver()) &&
        nzchar(title_text)) {

      title_grob <- grid::textGrob(
        title_text,
        x = unit(0.5, "npc"),
        just = "center",
        gp = grid::gpar(fontface = "bold")
      )

      body_w  <- sum(out$widths)
      title_w <- grid::grobWidth(title_grob)

      target_w <- unit.pmax(body_w, title_w)

      if (!is.null(params$position) &&
          params$position %in% c("left", "right")) {
        target_w <- unit.pmax(target_w, params$guide_width)
      }

      extra_w <- target_w - body_w
      left_extra  <- extra_w / 2
      right_extra <- extra_w - left_extra

      out <- gtable::gtable_add_cols(out, left_extra, pos = 0)
      out <- gtable::gtable_add_cols(out, right_extra, pos = ncol(out))

      title_h  <- grid::grobHeight(title_grob)
      spacer_h <- unit(1.2, "mm")

      out <- gtable::gtable_add_rows(out, heights = spacer_h, pos = 0)
      out <- gtable::gtable_add_rows(out, heights = title_h, pos = 0)

      out <- gtable::gtable_add_grob(
        out,
        title_grob,
        t = 1,
        l = 1,
        r = ncol(out),
        clip = "off"
      )

    } else {
      if (!is.null(params$position) &&
          params$position %in% c("left", "right")) {

        body_w <- sum(out$widths)
        target_w <- unit.pmax(body_w, params$guide_width)

        extra_w <- target_w - body_w
        left_extra  <- extra_w / 2
        right_extra <- extra_w - left_extra

        out <- gtable::gtable_add_cols(out, left_extra, pos = 0)
        out <- gtable::gtable_add_cols(out, right_extra, pos = ncol(out))
      }
    }

    out <- gtable::gtable_add_padding(out, elements$margin)

    out
  }
)

guide_image <- function(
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

  item_gap = unit(5.0, "mm"),
  row_gap = unit(3.0, "mm"),

  guide_width = unit(28, "mm")
) {
  if (is.null(direction)) {
    direction <- if (position %in% c("left", "right")) {
      "vertical"
    } else {
      "horizontal"
    }
  }

  new_guide(
    position = position,
    direction = direction,

    images = images,

    icon_width = icon_width,
    icon_height = icon_height,

    show_text = show_text,

    symbol_size = symbol_size,
    swatch_width = swatch_width,
    swatch_height = swatch_height,

    symbol_image_gap = symbol_image_gap,
    image_text_gap = image_text_gap,

    item_gap = item_gap,
    row_gap = row_gap,

    guide_width = guide_width,

    available_aes = c("image", "colour", "fill"),
    super = GuideImage
  )
}
