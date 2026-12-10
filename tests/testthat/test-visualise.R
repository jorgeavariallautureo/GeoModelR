# Tests for the 'projection' argument of plot_node(), plot_timeinterval()
# and plot_clade(). Maps are a small synthetic coastline object (no GPlates).

toy_maps <- function(ages) {
  sq <- sf::st_sf(id = 1, geometry = sf::st_sfc(sf::st_polygon(list(rbind(
    c(-100, 20), c(-40, 20), c(-40, 70), c(-100, 70), c(-100, 20)))),
    crs = 4326))
  cl <- rep(list(sq), length(ages))
  names(cl) <- as.character(ages)
  structure(list(type = "coastlines", coastlines = cl, model = "PALEOMAP",
                 max_age = max(ages), ages = ages, n_ages = length(ages),
                 failed = integer(0)),
            class = "geo_paleomaps")
}

test_that("projection is resolved: NULL, mollweide shortcut, PROJ strings", {
  expect_equal(BioContinuum:::.resolve_projection("mollweide"),
               sf::st_crs("+proj=moll"))
  expect_equal(BioContinuum:::.resolve_projection("Mollweide"),
               sf::st_crs("+proj=moll"))
  expect_equal(BioContinuum:::.resolve_projection("+proj=robin"),
               sf::st_crs("+proj=robin"))
  expect_error(BioContinuum:::.resolve_projection("notaproj"), "not recognised")
  expect_error(BioContinuum:::.resolve_projection(c("a", "b")), "must be NULL")
})

test_that("plot_node() draws in the default and in other projections", {
  geo  <- example_geo()
  maps <- toy_maps(64)
  invisible(capture.output({
    p0 <- plot_node(geo, "Node-00008", maps = maps)
    p1 <- plot_node(geo, "Node-00008", maps = maps, projection = "mollweide")
    p2 <- plot_node(geo, "Node-00008", maps = maps, projection = "+proj=robin",
                    bbox = c(-100, -40, 20, 70))
  }))
  expect_s3_class(p0, "ggplot")
  expect_null(p0$coordinates$crs)                       # flat map as before
  expect_equal(p1$coordinates$crs, sf::st_crs("+proj=moll"))
  expect_equal(p2$coordinates$crs, sf::st_crs("+proj=robin"))
  expect_no_error(ggplot2::ggplot_build(p1))
  expect_no_error(ggplot2::ggplot_build(p2))
  # new point defaults
  pts <- p0$layers[[length(p0$layers)]]
  expect_equal(pts$aes_params$size, 1.5)
  expect_equal(pts$aes_params$alpha, 0.4)
})

test_that("plot_timeinterval() and plot_clade() accept a projection", {
  geo  <- example_geo()
  maps <- toy_maps(52)
  p1 <- suppressMessages(plot_timeinterval(geo, age_min = 40, age_max = 64,
                                           modern_coords = FALSE, map_age = 52,
                                           maps = maps,
                                           projection = "mollweide"))
  lemurs <- find_tips(geo, "^(Lemur|Eulemur|Varecia)_")
  p2 <- suppressMessages(plot_clade(geo, tips = lemurs, modern_coords = FALSE,
                                    map_age = 52, maps = maps,
                                    projection = "mollweide"))
  expect_equal(p1$coordinates$crs, sf::st_crs("+proj=moll"))
  expect_equal(p2$coordinates$crs, sf::st_crs("+proj=moll"))
  expect_no_error(ggplot2::ggplot_build(p1))
  expect_no_error(ggplot2::ggplot_build(p2))
})

test_that("plot_timeinterval() draws internal nodes on top, smaller symbols", {
  geo  <- example_geo()
  maps <- toy_maps(52)
  p <- suppressMessages(plot_timeinterval(geo, age_min = 40, age_max = 64,
                                          modern_coords = FALSE, map_age = 52,
                                          maps = maps))
  lyr <- p$layers[[length(p$layers)]]
  expect_equal(lyr$aes_params$size, 2)
  expect_equal(lyr$aes_params$alpha, 0.75)
  tips <- lyr$data$is_tip
  expect_true(all(diff(as.integer(!tips)) >= 0))   # all tips before internals
  expect_no_error(ggplot2::ggplot_build(p))
})
