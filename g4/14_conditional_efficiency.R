# 14_conditional_efficiency.R
# Group A, PEA project 4, idea B (teaching load as an environmental factor Z).
# Conditional efficiency (Daraio and Simar, 2005, 2007) of the research-only frontier of 12.
#
# SIMPLIFIED, DESCRIPTIVE VERSION: uniform window on Z, documented FEAR dea with a restricted
# reference set, global bandwidth (Sheather-Jones rule with the Daraio-Simar expansion factor).
# A full implementation with data-driven conditional bandwidths (Badin, Daraio and Simar, 2010),
# smooth kernels and inference on the ratio is left as a future extension, as suggested by the
# instructor (reply of 28 November 2026).
#
# Data, inputs, output and estimator are read from g4/12 (table_12_efficiency.csv and
# table_12_efficiency_summary.csv): 183 university-years 2021-2023, inputs in t-1 (research
# staff and deflated current costs), output Scopus publications in t.
# Z = lag_log_teaching_load = log(students / faculty) in t-1.
# Output orientation, Farrell metric: lambda >= 1, 1 = frontier.
#
# Estimator: the conditional version of the estimator chosen in 12 (estimator_short).
# FEAR 5.0 has no documented conditional-efficiency function, so the conditional score of
# observation i is computed with the documented dea() (or fdh()) using as reference set
# (XREF, YREF) the observations with |z_j - z_i| <= h. With a kernel of compact support
# (Epanechnikov) the conditional DEA/FDH depends only on which observations are inside the
# window. The internal, undocumented FEAR:::dea.cond is used only as a cross-check, and only
# if RUN_SENSITIVITY = TRUE. The internal functions bw.condeff and fdh.cond are never called:
# in our tests of 28 November 2026 bw.condeff corrupted the R session (a later rm() failed)
# and returned the same h for every estimator, and fdh.cond terminated R.
#
# Ratio (output orientation, as in Badin, Daraio and Simar, 2012; course notes, section 18):
# R(x, y | z) = lambda(x, y | z) / lambda(x, y) <= 1 measures the local shift of the frontier
# due to Z. Each observation is in its own window, so the conditional reference set is a
# subset of the full one: lambda(x, y | z) >= 1 and R <= 1. The script stops otherwise.
# Reading rule (output orientation, Farrell): a rising curve of R against Z means a
# favourable Z, a falling curve an unfavourable Z, a flat curve no visible role of Z.
#
# Bandwidth: Sheather-Jones (stats::bw.SJ, method "ste") on the 183 values of Z. bw.SJ
# returns the standard deviation of the smoothing kernel; an Epanechnikov kernel with that
# standard deviation has half-width sqrt(5) * bw. The half-width is then expanded by the factor
# 1 + n^(-1/(p+q)) of Daraio and Simar (2005) (course notes, p. 168: "we expand the bandwidth
# by a factor 1 + n^(-1/(p+q))"), with n = 183 and p + q = 3. A global bandwidth is used
# instead of the local k-NN bandwidth of Daraio and Simar, for simplicity; hence the
# sensitivity runs with h x 0.5 and h x 2.
#
# Separability: test.sep.cont.fast (Daraio, Simar and Wilson, 2018; Simar and Wilson, 2025),
# same estimator, NSPLIT = 1000, fixed seed. The test chooses its own bandwidths inside each
# sample split: it does not use h, so there is one result for all three bandwidths.
#
# LIMITS (also in table_14_notes.csv): descriptive conditional comparison, not a causal
# effect; Z is not exogenous; the 183 observations are not independent (each university
# appears three times); conditional efficiency is not overall university quality.
#
# Run through run_all_g4.R after 13 (working directory = PEA_GroupA). Runtime: about 3 minutes.
# Inputs:  output/tables/table_12_efficiency.csv, table_12_efficiency_summary.csv
# Outputs: output/tables/table_14_conditional_efficiency.csv, table_14_curve.csv,
#          table_14_summary.csv, table_14_notes.csv;
#          output/figures/fig_14_conditional_ratio.png and .pdf
# Figure (29 November 2026): curves and band are drawn only where the window around the grid
# point contains at least 5 universities; table_14_curve.csv marks the excluded stretches in
# the column excluded_from_figure. No estimate changes.

library(FEAR)

tab_dir <- file.path("output", "tables")
fig_dir <- file.path("output", "figures")
dir.create(tab_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
if (!exists("RUN_SENSITIVITY")) RUN_SENSITIVITY <- TRUE

SEED <- 20261122L
NSPLIT <- 1000L
B_BAND <- 999L               # bootstrap replications (over universities) for the curve band
MULTIPLIERS <- c(0.5, 1, 2)  # h x 0.5, main h, h x 2
MIN_NEIGHBOURS <- 10L        # flag: fewer than 10 observations in the window
MIN_OTHER_UNIVERSITIES <- 5L # flag: fewer than 5 other universities in the window
LOESS_SPAN <- 0.75
HUMANITIES <- c("Napoli L'Orientale", "Siena Stranieri", "Perugia Stranieri")
HUMANITIES_SHORT <- c("L'Orientale", "Siena Str.", "Perugia Str.")


# 1. DATA, INPUTS AND ESTIMATOR FROM 12 -------------------------------------------

main <- read.csv(file.path(tab_dir, "table_12_efficiency.csv"), check.names = FALSE)
main_summary <- read.csv(file.path(tab_dir, "table_12_efficiency_summary.csv"),
                         check.names = FALSE)
total <- main_summary[main_summary$period == "2021-2023", ]
stopifnot(nrow(main) == 183L, nrow(total) == 1L,
          total$estimator_short %in% c("DEA CRS", "DEA VRS", "FDH"),
          all(HUMANITIES %in% main$id))
inputs <- strsplit(total$input_columns, ";", fixed = TRUE)[[1]]
stopifnot(all(c(inputs, "publications", "lag_log_teaching_load") %in% names(main)))
estimator <- total$estimator_short
rts_code <- switch(estimator, "DEA CRS" = 3L, "DEA VRS" = 1L, "FDH" = NA_integer_)
sep_estimator <- switch(estimator, "DEA CRS" = 3L, "DEA VRS" = 2L, "FDH" = 1L)

X <- t(as.matrix(main[, inputs]))
Y <- t(as.matrix(main$publications))
z <- main$lag_log_teaching_load
n <- ncol(X)
p <- nrow(X)
q <- nrow(Y)

frontier_score <- function(i, ref) {
  check <- sum(ref) > p + q   # FEAR refuses fewer reference units than p + q without errchk = FALSE
  if (estimator == "FDH") {
    fdh(XOBS = X[, i, drop = FALSE], YOBS = Y[, i, drop = FALSE],
        XREF = X[, ref, drop = FALSE], YREF = Y[, ref, drop = FALSE],
        ORIENTATION = 2, METRIC = 2, errchk = check)
  } else {
    dea(XOBS = X[, i, drop = FALSE], YOBS = Y[, i, drop = FALSE],
        XREF = X[, ref, drop = FALSE], YREF = Y[, ref, drop = FALSE],
        RTS = rts_code, ORIENTATION = 2, METRIC = 2, errchk = check)
  }
}

# The unconditional scores must reproduce 12.
lambda <- vapply(seq_len(n), function(i) frontier_score(i, rep(TRUE, n)), numeric(1))
if (!isTRUE(all.equal(lambda, main$efficiency_farrell, tolerance = 1e-8))) {
  stop("The unconditional scores do not reproduce table_12_efficiency.csv.")
}


# 2. BANDWIDTHS ---------------------------------------------------------------------

bw_sj <- bw.SJ(z, method = "ste")          # SD of the smoothing kernel
halfwidth_sj <- sqrt(5) * bw_sj             # half-width of an Epanechnikov kernel with that SD
expansion <- 1 + n^(-1 / (p + q))           # Daraio and Simar (2005)
h_main <- halfwidth_sj * expansion
h_values <- h_main * MULTIPLIERS
h_labels <- c("h x 0.5", "h (main)", "h x 2")
h_codes <- c("h050", "h100", "h200")


# 3. CONDITIONAL SCORES, RATIOS AND NEIGHBOURS ------------------------------------

conditional <- list()
for (k in seq_along(h_values)) {
  h <- h_values[k]
  windows <- lapply(seq_len(n), function(i) abs(z - z[i]) <= h)
  lambda_c <- vapply(seq_len(n), function(i) frontier_score(i, windows[[i]]), numeric(1))
  n_neighbours <- vapply(windows, sum, integer(1))
  n_other <- vapply(seq_len(n), function(i) {
    length(unique(main$id[windows[[i]] & main$id != main$id[i]]))
  }, integer(1))
  ratio <- lambda_c / lambda
  if (any(!is.finite(lambda_c)) || any(lambda_c < 1 - 1e-9)) {
    stop("Conditional Farrell scores below 1 or not finite for ", h_labels[k], ".")
  }
  if (any(ratio > 1 + 1e-9)) stop("R > 1 for ", h_labels[k], ": check the reference sets.")
  conditional[[k]] <- data.frame(
    id = main$id, year = main$year, lag_log_teaching_load = z,
    humanities = main$id %in% HUMANITIES,
    bandwidth = h_labels[k], multiplier = MULTIPLIERS[k], h = h,
    efficiency_farrell = lambda, conditional_farrell = lambda_c, ratio_R = ratio,
    n_neighbours = n_neighbours, n_other_universities = n_other,
    flag_lt10_neighbours = n_neighbours < MIN_NEIGHBOURS,
    flag_lt5_other_universities = n_other < MIN_OTHER_UNIVERSITIES)
}
conditional_long <- do.call(rbind, conditional)
write.csv(conditional_long, file.path(tab_dir, "table_14_conditional_efficiency.csv"),
          row.names = FALSE)


# 4. OPTIONAL CROSS-CHECK WITH THE INTERNAL FEAR:::dea.cond -----------------------

cross_check <- "Not run (RUN_SENSITIVITY = FALSE)."
if (RUN_SENSITIVITY && estimator != "FDH") {
  dea_cond <- get("dea.cond", envir = asNamespace("FEAR"))
  diffs <- vapply(seq_along(h_values), function(k) {
    internal <- dea_cond(X, Y, matrix(z, nrow = 1), bw = h_values[k], RTS = rts_code,
                         ORIENTATION = 2, METRIC = 2)
    max(abs(internal - conditional[[k]]$conditional_farrell))
  }, numeric(1))
  if (any(diffs > 1e-8)) stop("Cross-check failed: FEAR:::dea.cond differs from dea() on the windows.")
  cross_check <- paste0("Run (RUN_SENSITIVITY = TRUE): the internal FEAR:::dea.cond gives the same ",
                        "conditional scores for the three bandwidths (largest absolute difference ",
                        format(signif(max(diffs), 2)), ").")
} else if (RUN_SENSITIVITY) {
  cross_check <- "Not applicable: the estimator of 12 is FDH and fdh.cond is never called."
}


# 5. SEPARABILITY TEST ------------------------------------------------------------

set.seed(SEED)
separability <- test.sep.cont.fast(X = X, Y = Y, Z = matrix(z, nrow = 1),
                                   ESTIMATOR = sep_estimator, ORIENTATION = 2, METRIC = 2,
                                   NSPLIT = NSPLIT)
stopifnot(length(separability) == 3L, all(separability %in% c(0L, 1L)))
sep_text <- function(x) ifelse(x == 1L, "rejected", "not rejected")


# 6. SMOOTH CURVES AND BOOTSTRAP BAND (OVER UNIVERSITIES) -------------------------

z_grid <- seq(min(z), max(z), length.out = 101)
fit_curve <- function(dat) {
  fit <- loess(ratio_R ~ lag_log_teaching_load, data = dat, span = LOESS_SPAN, degree = 2,
               control = loess.control(surface = "direct"))
  as.numeric(predict(fit, newdata = data.frame(lag_log_teaching_load = z_grid)))
}
curves <- sapply(conditional, fit_curve)
colnames(curves) <- paste0("fit_", h_codes)

set.seed(SEED)
universities <- unique(main$id)
rows_by_university <- split(seq_len(n), main$id)
main_conditional <- conditional[[2]]
band_draws <- replicate(B_BAND, {
  draw <- sample(universities, length(universities), replace = TRUE)
  fit_curve(main_conditional[unlist(rows_by_university[draw], use.names = FALSE), ])
})
band <- t(apply(band_draws, 1, quantile, probs = c(0.025, 0.975), na.rm = TRUE))
# Figure support (added 29 November 2026; the estimates above are unchanged): a grid point is
# drawn only if its window |z - grid| <= h contains at least MIN_OTHER_UNIVERSITIES distinct
# universities (a grid point belongs to no university, so all of them are "other").
grid_universities <- sapply(h_values, function(h) vapply(z_grid, function(g)
  length(unique(main$id[abs(z - g) <= h])), integer(1)))
drawn <- grid_universities >= MIN_OTHER_UNIVERSITIES
stopifnot(all(apply(drawn, 2, function(d) sum(rle(d)$values) == 1L)))   # one drawn stretch per h
curve_names <- c("h x 0.5", "h (main) and band", "h x 2")
excluded_from_figure <- apply(!drawn, 1, function(ex)
  if (any(ex)) paste(curve_names[ex], collapse = "; ") else "none")
curve_table <- data.frame(lag_log_teaching_load = z_grid, curves,
                          band95_low_h100 = band[, 1], band95_high_h100 = band[, 2],
                          excluded_from_figure = excluded_from_figure)
write.csv(curve_table, file.path(tab_dir, "table_14_curve.csv"), row.names = FALSE)


# 7. SUMMARY TABLE ------------------------------------------------------------------

z_points <- quantile(z, c(0.1, 0.5, 0.9), names = FALSE)
curve_at <- function(k, zp) {
  fit <- loess(ratio_R ~ lag_log_teaching_load, data = conditional[[k]], span = LOESS_SPAN,
               degree = 2, control = loess.control(surface = "direct"))
  as.numeric(predict(fit, newdata = data.frame(lag_log_teaching_load = zp)))
}
summary_table <- do.call(rbind, lapply(seq_along(h_values), function(k) {
  d <- conditional[[k]]
  at <- curve_at(k, z_points)
  data.frame(
    bandwidth = h_labels[k], multiplier = MULTIPLIERS[k], h_halfwidth = h_values[k],
    bandwidth_method = "bw.SJ(Z) x sqrt(5) x (1 + n^(-1/(p+q)))",
    estimator = estimator,
    mean_neighbours = mean(d$n_neighbours), min_neighbours = min(d$n_neighbours),
    mean_other_universities = mean(d$n_other_universities),
    min_other_universities = min(d$n_other_universities),
    n_flag_lt10_neighbours = sum(d$flag_lt10_neighbours),
    n_flag_lt5_other_universities = sum(d$flag_lt5_other_universities),
    median_R = median(d$ratio_R),
    share_conditional_eq_1 = mean(abs(d$conditional_farrell - 1) < 1e-9),
    curve_at_z_p10 = at[1], curve_at_z_p50 = at[2], curve_at_z_p90 = at[3],
    separability_10 = sep_text(separability[1]), separability_5 = sep_text(separability[2]),
    separability_1 = sep_text(separability[3]),
    separability_uses_own_bandwidth = TRUE)
}))
write.csv(summary_table, file.path(tab_dir, "table_14_summary.csv"), row.names = FALSE)


# 8. FIGURE (READABLE IN BLACK AND WHITE) -----------------------------------------

year_pch <- c("2021" = 21, "2022" = 24, "2023" = 22)
draw_figure <- function() {
  d <- main_conditional
  shown <- curves
  shown[!drawn] <- NA                       # curves only where the window has >= 5 universities
  band_rows <- which(drawn[, 2])
  par(mar = c(13.5, 5, 5.5, 2))
  plot(d$lag_log_teaching_load, d$ratio_R, type = "n", ylim = c(0, 1.05),
       xlab = "Teaching load: log(students / faculty), t-1",
       ylab = "R = conditional / unconditional Farrell score")
  title(main = "Conditional efficiency relative to the teaching load (simplified, descriptive)",
        line = 3.6)
  mtext(paste0(estimator, ", output orientation; inputs: ", total$inputs_short,
               "; output: publications. Main h = ", sprintf("%.3f", h_values[2]),
               " (h x 0.5 = ", sprintf("%.3f", h_values[1]), ", h x 2 = ",
               sprintf("%.3f", h_values[3]), ")."), side = 3, line = 1.2, cex = 0.8)
  polygon(c(z_grid[band_rows], rev(z_grid[band_rows])),
          c(band[band_rows, 1], rev(band[band_rows, 2])), col = "grey85", border = NA)
  abline(h = 1, lty = 3, col = "grey40")
  few <- d$flag_lt5_other_universities
  points(d$lag_log_teaching_load, d$ratio_R, pch = year_pch[as.character(d$year)],
         bg = ifelse(few, "white", "grey45"), col = "black", cex = 1.1)
  lines(z_grid, shown[, 1], lty = 2, lwd = 2)
  lines(z_grid, shown[, 3], lty = 3, lwd = 2.5)
  lines(z_grid, shown[, 2], lty = 1, lwd = 2.5)
  # Humanities labels: to the left near the right edge, below the points crowded at R = 1.
  # Points crowded in 2.9 < Z < 3.3 get staggered labels in the empty area below the curves,
  # with a thin leader line, so that no two labels overlap.
  hum <- which(d$humanities)
  hum_labels <- paste(HUMANITIES_SHORT[match(d$id[hum], HUMANITIES)], d$year[hum] %% 100)
  crowded <- d$lag_log_teaching_load[hum] > 2.9 & d$lag_log_teaching_load[hum] < 3.3
  label_pos <- ifelse(d$lag_log_teaching_load[hum] > 3.85, 2,
                      ifelse(d$ratio_R[hum] > 0.97, 1, 4))
  text(d$lag_log_teaching_load[hum][!crowded], d$ratio_R[hum][!crowded],
       labels = hum_labels[!crowded], pos = label_pos[!crowded], cex = 0.65, offset = 0.4)
  moved <- hum[crowded][order(d$lag_log_teaching_load[hum][crowded])]
  label_y <- 0.72 - 0.06 * (seq_along(moved) - 1)
  segments(d$lag_log_teaching_load[moved], label_y + 0.02, d$lag_log_teaching_load[moved],
           d$ratio_R[moved] - 0.015, col = "grey45", lwd = 0.8)
  text(d$lag_log_teaching_load[moved], label_y,
       labels = hum_labels[match(moved, hum)], cex = 0.65)
  # Legend filled by column: curves | band and symbol fill | year shapes.
  legend("bottom", inset = c(0, -0.42), xpd = NA, ncol = 3, bty = "n", cex = 0.8,
         legend = c("Smooth curve, main h", "Smooth curve, h x 0.5", "Smooth curve, h x 2",
                    "95% band, main h (university bootstrap)",
                    paste0("Filled: >= ", MIN_OTHER_UNIVERSITIES, " other universities in the window"),
                    paste0("Open: < ", MIN_OTHER_UNIVERSITIES, " other universities in the window"),
                    "Circle: 2021", "Triangle: 2022", "Square: 2023"),
         lty = c(1, 2, 3, NA, NA, NA, NA, NA, NA), lwd = c(2.5, 2, 2.5, NA, NA, NA, NA, NA, NA),
         pch = c(NA, NA, NA, 15, 21, 21, 21, 24, 22),
         pt.bg = c(NA, NA, NA, NA, "grey45", "white", "grey45", "grey45", "grey45"),
         col = c("black", "black", "black", "grey85", "black", "black", "black", "black", "black"),
         pt.cex = c(NA, NA, NA, 2, 1.1, 1.1, 1.1, 1.1, 1.1))
  mtext(paste("R(x,y|z) = lambda(x,y|z)/lambda(x,y) <= 1 (Badin, Daraio, Simar 2012).",
              "Rising = favourable load, falling = unfavourable, flat = no visible role."),
        side = 1, line = 8.4, cex = 0.75)
  mtext(paste("At both ends of Z the windows contain fewer universities, so R falls partly mechanically",
              "(fewer reference units bring the conditional frontier closer to the data)."),
        side = 1, line = 9.4, cex = 0.75)
  mtext(paste("Simplified version: uniform window, global bandwidth; data-driven conditional bandwidths,",
              "smooth kernels and inference on R left as a future extension."),
        side = 1, line = 10.4, cex = 0.75)
  mtext(paste("Descriptive, not causal; 183 university-years, not independent; the band reflects",
              "resampling of universities only and ignores the estimation error in R."),
        side = 1, line = 11.4, cex = 0.75)
  drawn_range <- function(k) sprintf("%.2f-%.2f", min(z_grid[drawn[, k]]), max(z_grid[drawn[, k]]))
  mtext(paste0("Curves and band are drawn only where the window contains at least ", MIN_OTHER_UNIVERSITIES,
               " universities (Z ranges: h x 0.5, ", drawn_range(1), "; main h, ", drawn_range(2),
               "; h x 2, ", drawn_range(3), ")."),
        side = 1, line = 12.4, cex = 0.75)
}
png(file.path(fig_dir, "fig_14_conditional_ratio.png"), width = 1600, height = 1100, res = 150)
draw_figure()
dev.off()
pdf(file.path(fig_dir, "fig_14_conditional_ratio.pdf"), width = 16 / 1.5, height = 11 / 1.5)
draw_figure()
dev.off()


# 9. NOTES ----------------------------------------------------------------------------

notes <- data.frame(topic = character(0), note = character(0))
add_note <- function(topic, text) notes[nrow(notes) + 1L, ] <<- c(topic, text)
add_note("Scope", paste0("Simplified, descriptive conditional efficiency: uniform window on Z, documented ",
                         "FEAR ", if (estimator == "FDH") "fdh" else "dea", " with a restricted reference set, ",
                         "global bandwidth (Sheather-Jones rule with the Daraio-Simar expansion factor). ",
                         "A full implementation with data-driven conditional bandwidths (Badin, Daraio and ",
                         "Simar, 2010), smooth kernels and inference on the ratio is left as a future ",
                         "extension, as suggested by the instructor (28 November 2026)."))
add_note("Data", paste0("Read from g4/12: ", n, " university-years 2021-2023; inputs: ",
                        total$inputs_label, "; output: Scopus publications in t; Z = ",
                        "lag_log_teaching_load = log(students / faculty) in t-1. The unconditional ",
                        "scores reproduce table_12_efficiency.csv."))
add_note("Estimator", paste0("Conditional version of the estimator of 12 (", estimator, "), output ",
                             "orientation, Farrell metric. Computed with the documented ",
                             if (estimator == "FDH") "fdh()" else "dea()", " using as reference set ",
                             "the observations in the uniform window |z_j - z_i| <= h; the half-width is ",
                             "calibrated as that of an Epanechnikov kernel with the Sheather-Jones standard ",
                             "deviation. Windows pool 2021-2023, as the frontier of 12."))
add_note("FEAR functions", paste("FEAR 5.0 has no documented conditional-efficiency function.",
                                  "The internal bw.condeff and fdh.cond are never called: in tests of",
                                  "28 November 2026 bw.condeff corrupted the R session and returned the",
                                  "same h for every estimator, and fdh.cond terminated R."))
add_note("Cross-check", cross_check)
add_note("Bandwidth", paste0("bw.SJ (Sheather-Jones, method 'ste') on the ", n, " values of Z = ",
                             sprintf("%.4f", bw_sj), " (standard deviation of the kernel). Half-width of ",
                             "an Epanechnikov window with that standard deviation: sqrt(5) x bw = ",
                             sprintf("%.4f", halfwidth_sj), ". Expanded by 1 + n^(-1/(p+q)) = ",
                             sprintf("%.4f", expansion), " (Daraio and Simar, 2005; n = ", n,
                             ", p + q = ", p + q, "): main h = ", sprintf("%.4f", h_main), "."))
add_note("Bandwidth choice", paste("A global bandwidth is used instead of the local k-NN bandwidth of",
                                    "Daraio and Simar, for simplicity; hence the sensitivity runs with",
                                    "h x 0.5 and h x 2. bw.SJ targets the density of Z, not the conditional",
                                    "frontier: it is a transparent data-based choice, not an optimal one."))
add_note("Neighbours", paste0("n_neighbours counts the observations in the window, the observation ",
                              "itself included; n_other_universities counts distinct other universities. ",
                              "Flags: fewer than ", MIN_NEIGHBOURS, " neighbours; fewer than ",
                              MIN_OTHER_UNIVERSITIES, " other universities. The second is the relevant one: ",
                              "the same university in other years is not a real comparison. Z varies ",
                              "little within universities, so many neighbours are the same university."))
add_note("Reading rule", paste("Following Badin, Daraio and Simar (2012) (course notes, section 18), in the",
                                "output orientation R(x,y|z) = lambda(x,y|z) / lambda(x,y) <= 1 measures the",
                                "local shift of the frontier due to Z (Farrell scores >= 1). Each observation is in its own window, so lambda(x, y | z) >= 1",
                                "and R <= 1; the script stops otherwise (both verified). A rising curve",
                                "of R against Z means a favourable Z, a falling curve an unfavourable Z,",
                                "a flat curve no visible role of Z."))
add_note("Separability test", paste0("test.sep.cont.fast, ESTIMATOR = ", sep_estimator, ", ORIENTATION = 2, ",
                                     "METRIC = 2, NSPLIT = ", NSPLIT, ", NBCR = 100, IKERN = 1 (Epanechnikov), ",
                                     "seed ", SEED, ". Null hypothesis of separability (the frontier does not ",
                                     "depend on Z): ", sep_text(separability[1]), " at 10%, ",
                                     sep_text(separability[2]), " at 5%, ", sep_text(separability[3]),
                                     " at 1%. Non-rejection does not prove separability."))
add_note("Separability test bandwidth", paste("The test chooses its own bandwidths inside each sample split",
                                               "and does not use h: one result for all three bandwidths.",
                                               "With NSPLIT = 1 FEAR could not optimise the bandwidth, on these",
                                               "data and on simulated data, and the multi-split version returns",
                                               "no error flag. On simulated data (28 November 2026) the",
                                               "multi-split version did not reject when Z had no effect (0 of 5",
                                               "samples) and rejected a strong effect of Z (5 of 5)."))
add_note("Boundary effect", paste("At both ends of the range of Z the windows are one-sided and contain",
                                   "fewer observations and universities (see the flags). With fewer",
                                   "reference units the conditional frontier is closer to the data, so R",
                                   "falls partly mechanically there: a fall of the curve at the extremes",
                                   "is not by itself evidence that the load is unfavourable."))
add_note("Curves and band", paste0("loess of R on Z (span ", LOESS_SPAN, ", degree 2) for each h. 95% band ",
                                   "for the main h: percentile bootstrap over universities (", length(universities),
                                   " clusters, B = ", B_BAND, ", seed ", SEED, "): the band reflects resampling ",
                                   "of universities only and ignores the estimation error in R."))
add_note("Interpretation", paste("Descriptive conditional comparison, not a causal effect of the teaching",
                                  "load: Z is not exogenous (DAG of g4/16). The 183 observations are not",
                                  "independent (each university appears three times). Conditional",
                                  "efficiency is not overall university quality."))
write.csv(notes, file.path(tab_dir, "table_14_notes.csv"), row.names = FALSE)

cat("14 completed: main h = ", sprintf("%.4f", h_main), "; median R = ",
    paste(sprintf("%.3f", summary_table$median_R), collapse = " / "),
    " (h x 0.5 / h / h x 2); separability at 10/5/1%: ",
    paste(sep_text(separability), collapse = " / "), ".\n", sep = "")
