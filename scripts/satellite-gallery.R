satellite_preview <- function(source, preview_dir) {
  # Keep the source extension so a TIFF and a JPEG with the same name both work.
  filename <- paste0(basename(source), ".webp")
  destination <- file.path(preview_dir, filename)
  inputs <- c(source, "scripts/satellite-gallery.R")

  if (!file.exists(destination) || file.mtime(destination) < max(file.mtime(inputs))) {
    photo <- magick::image_read(source, coalesce = FALSE)[1]
    photo <- magick::image_orient(photo)
    photo <- magick::image_resize(photo, "1000x1000>")
    photo <- magick::image_convert(photo, colorspace = "sRGB")

    temporary <- tempfile(tmpdir = preview_dir, fileext = ".webp")
    on.exit(unlink(temporary))
    magick::image_write(
      magick::image_strip(photo),
      temporary,
      format = "webp",
      depth = 8,
      quality = 80
    )
    if (!file.rename(temporary, destination)) {
      stop("Could not save satellite preview ", destination)
    }
  }

  file.path(preview_dir, utils::URLencode(filename, reserved = TRUE, repeated = TRUE))
}

satellite_gallery <- function(source_dir, preview_dir) {
  sources <- list.files(source_dir, pattern = "\\.(avif|gif|heic|jpe?g|png|tiff?|webp)$",
                        ignore.case = TRUE, full.names = TRUE)
  if (!length(sources)) return(invisible(NULL))

  dir.create(preview_dir, recursive = TRUE, showWarnings = FALSE)
  photos <- vapply(sources, satellite_preview, character(1), preview_dir = preview_dir,
                   USE.NAMES = FALSE)
  tags <- htmltools::tags
  panels <- lapply(rep_len(photos, 3), function(src) {
    tags$div(class = "satellite-panel", tags$noscript(tags$img(src = src, alt = "")))
  })
  gallery <- tags$div(
    class = "satellite-gallery", role = "img", `aria-label` = "Satellite views of Earth",
    `data-photos` = as.character(jsonlite::toJSON(photos)), panels
  )
  knitr::raw_html(as.character(gallery))
}
