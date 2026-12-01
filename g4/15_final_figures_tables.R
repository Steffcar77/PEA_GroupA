# 15_final_figures_tables.R
# Group A, PEA project 4. Presentation assets from existing outputs only.
# Run through run_all_g4.R (also in its --presentation-only mode). No model fitting or new
# dependencies. Figures: 16:9 PNG and vector PDF; tables: CSV and a self-contained HTML index.
# Inputs:  output/tables/table_sample_flow.csv, table_sample_descriptives.csv,
#          table_08_ratio_sd.csv, table_10_ols_wide.csv, table_12_efficiency.csv,
#          table_12_efficiency_summary.csv, table_12_sample_comparison.csv,
#          table_13_robustness_summary.csv; output/g4_project_panel_2020_2023.csv (2018 field
#          shares) (the HTML index also links the outputs of 14 and 16)
# Outputs: output/tables/table_15_sample_flow.csv, table_15_sample_descriptives.csv,
#          table_15_sample_comparison.csv, table_15_ols_results.csv,
#          table_15_frontier_robustness.csv, table_15_university_quadrants.csv,
#          table_15_quadrant_profiles.csv, table_15_efficiency_load.csv,
#          table_15_efficiency_correlates.csv (descriptive, added 29 Nov 2026),
#          table_15_inputs_outputs_by_year.csv, table_15_university_inputs.csv (descriptive,
#          added 1 Dec 2026, from table_12_efficiency.csv), table_15_presentation.html; output/figures/fig_15_variation, fig_15_efficiency_vs_load,
#          fig_15_robustness, fig_15_university_quadrants (.png and .pdf)

tab_dir <- file.path("output", "tables")
fig_dir <- file.path("output", "figures")
read_table <- function(name) read.csv(file.path(tab_dir, name), check.names = FALSE)
flow <- read_table("table_sample_flow.csv")
desc <- read_table("table_sample_descriptives.csv")
ols <- read_table("table_10_ols_wide.csv")
variation <- read_table("table_08_ratio_sd.csv")
eff <- read_table("table_12_efficiency.csv")
rob <- read_table("table_13_robustness_summary.csv")
comparison <- read_table("table_12_sample_comparison.csv")
eff_summary <- read_table("table_12_efficiency_summary.csv")
# Estimator of the main frontier, as chosen by the fixed rule in g4/12.
main_estimator <- eff_summary$estimator_short[eff_summary$period == "2021-2023"]
main_inputs_short <- eff_summary$inputs_short[eff_summary$period == "2021-2023"]
main_inputs_label <- eff_summary$inputs_label[eff_summary$period == "2021-2023"]
stopifnot(length(main_estimator) == 1L, main_estimator %in% c("DEA CRS", "DEA VRS", "FDH"),
          length(main_inputs_short) == 1L, nzchar(main_inputs_short))

# Validate the presentation inputs; never silently drop missing observations.
stopifnot(nrow(eff) == 183L, length(unique(eff$id)) == 61L,
          !anyDuplicated(paste(eff$id, eff$year)),
          all(table(eff$id) == 3L), all(eff$year %in% 2021:2023),
          all(is.finite(eff$efficiency_farrell)), all(eff$efficiency_farrell >= 1 - 1e-8),
          all(is.finite(eff$publications)), all(eff$publications > 0),
          all(is.finite(eff$lag_log_teaching_load)),
          all(is.finite(eff$ci95_low)), all(is.finite(eff$ci95_high)),
          all(eff$ci95_low > 0), all(eff$ci95_low <= eff$ci95_high),
          nrow(variation) == 4L, nrow(rob) >= 2L, grepl("^Main", rob$version[1]),
          identical(names(ols)[-1], paste0("(", 1:8, ")")),
          rob$estimator[1] == main_estimator,
          is.logical(eff$ci_unstable_m_lt_10))

eff$efficiency <- 1 / eff$efficiency_farrell
quad <- aggregate(cbind(efficiency, publications) ~ id, data = eff, FUN = median)
names(quad) <- c("university", "median_efficiency", "median_publications")
x_mid <- median(quad$median_efficiency)
y_mid <- median(quad$median_publications)
quad$efficiency_group <- ifelse(quad$median_efficiency >= x_mid,
                               "At or above median", "Below median")
quad$publication_group <- ifelse(quad$median_publications >= y_mid,
                                "At or above median", "Below median")
quad$efficiency_cutoff <- x_mid
quad$publication_cutoff <- y_mid

# Descriptive profiles and correlates (added 29 November 2026). Same per-university medians
# over 2021-2023 as the quadrants. Spearman correlations with asymptotic p-values
# (exact = FALSE: ties at efficiency 1); descriptive statistics, not effects.
panel <- read.csv(file.path("output", "g4_project_panel_2020_2023.csv"))
shares <- unique(panel[, c("id", "medicine_share18", "engphys_share18", "ssh_share18")])
stopifnot(!anyDuplicated(shares$id), setequal(shares$id, eff$id),
          identical(shares$id[!complete.cases(shares)], "Siena Stranieri"))
eff$students_per_faculty <- exp(eff$lag_log_teaching_load)
eff$fellows_phd_per_faculty <- (eff$fellows_lag + eff$phd_lag) / eff$faculty_lag
eff$cost_per_research_staff_k <- 1000 * eff$cost_real_lag / eff$research_staff_lag
profile_vars <- c("efficiency", "publications", "students_per_faculty", "faculty_lag",
                  "fellows_phd_per_faculty", "cost_per_research_staff_k", "lag_log_teaching_load")
uni <- aggregate(eff[, profile_vars], by = list(university = eff$id), FUN = median)
uni <- merge(uni, shares, by.x = "university", by.y = "id")
uni <- uni[match(quad$university, uni$university), ]
stopifnot(nrow(uni) == 61L, isTRUE(all.equal(uni$efficiency, quad$median_efficiency)),
          isTRUE(all.equal(uni$publications, quad$median_publications)))
uni$quadrant <- paste0(ifelse(quad$publication_group == "Below median", "Small", "Large"), ", ",
                       ifelse(quad$efficiency_group == "Below median", "less efficient", "more efficient"))
quadrant_order <- c("Large, more efficient", "Small, more efficient",
                    "Large, less efficient", "Small, less efficient")
stopifnot(all(uni$quadrant %in% quadrant_order))
profile_row <- function(d, label) {
  data.frame(quadrant = label, n_universities = nrow(d),
             median_efficiency = median(d$efficiency),
             median_publications = median(d$publications),
             median_students_per_faculty = median(d$students_per_faculty),
             median_faculty = median(d$faculty_lag),
             median_fellows_phd_per_faculty = median(d$fellows_phd_per_faculty),
             median_cost_per_research_staff_k_eur2020 = median(d$cost_per_research_staff_k),
             n_with_field_shares = sum(!is.na(d$medicine_share18)),
             median_medicine_share18 = median(d$medicine_share18, na.rm = TRUE),
             median_engphys_share18 = median(d$engphys_share18, na.rm = TRUE),
             median_ssh_share18 = median(d$ssh_share18, na.rm = TRUE))
}
quadrant_profiles <- do.call(rbind, c(
  lapply(quadrant_order, function(q) profile_row(uni[uni$quadrant == q, ], q)),
  list(profile_row(uni, "All universities"))))

spearman <- function(x, y) {
  ok <- complete.cases(x, y)
  test <- suppressWarnings(cor.test(x[ok], y[ok], method = "spearman", exact = FALSE))
  c(n = sum(ok), spearman_rho = unname(test$estimate), p_value = test$p.value)
}
load_groups <- c(list("Pooled 2021-2023" = eff),
                 setNames(lapply(2021:2023, function(y) eff[eff$year == y, ]), 2021:2023))
block_a <- do.call(rbind, lapply(names(load_groups), function(g) {
  s <- spearman(load_groups[[g]]$efficiency, load_groups[[g]]$lag_log_teaching_load)
  data.frame(block = "(a) Spearman: efficiency vs lagged teaching load", group = g,
             n = s[["n"]], load_min = NA_real_, load_max = NA_real_,
             spearman_rho = s[["spearman_rho"]], p_value = s[["p_value"]],
             median_efficiency = NA_real_)
}))
load_breaks <- quantile(eff$lag_log_teaching_load, probs = 0:5 / 5, names = FALSE)
quintile <- cut(eff$lag_log_teaching_load, load_breaks, include.lowest = TRUE, labels = FALSE)
block_b <- do.call(rbind, lapply(1:5, function(k) {
  d <- eff[quintile == k, ]
  data.frame(block = "(b) Median efficiency by quintile of lagged teaching load (pooled)",
             group = paste0("Q", k), n = nrow(d), load_min = min(d$lag_log_teaching_load),
             load_max = max(d$lag_log_teaching_load), spearman_rho = NA_real_,
             p_value = NA_real_, median_efficiency = median(d$efficiency))
}))
efficiency_load <- rbind(block_a, block_b)
stopifnot(sum(block_b$n) == nrow(eff))

correlate_vars <- c(lag_log_teaching_load = "Lagged teaching load, log(students / faculty)",
                    medicine_share18 = "Medicine share, 2018",
                    engphys_share18 = "Engineering / physics share, 2018",
                    ssh_share18 = "Social sciences / humanities share, 2018")
efficiency_correlates <- do.call(rbind, lapply(names(correlate_vars), function(v) {
  s <- spearman(uni$efficiency, uni[[v]])
  data.frame(variable = correlate_vars[[v]], n = s[["n"]],
             spearman_rho = s[["spearman_rho"]], p_value = s[["p_value"]])
}))

# Inputs and outputs of the frontier by outcome year (added 1 December 2026). Frontier sample
# of g4/12: 183 university-years, 61 universities. Publications in t; inputs in t-1;
# current-management costs in million EUR, nominal and deflated to 2020 prices (ISTAT NIC).
io_vars <- c(publications = "Scopus publications (t)",
             faculty_lag = "Faculty (t-1)",
             fellows_lag = "Research fellows (t-1)",
             phd_lag = "PhD students (t-1)",
             research_staff_lag = "Research staff = faculty + fellows + PhD students (t-1)",
             cost_nominal_lag = "Current-management costs, nominal, million EUR (t-1)",
             cost_real_lag = "Current-management costs, deflated, million EUR at 2020 prices (t-1)")
stopifnot(all(complete.cases(eff[names(io_vars)])), all(table(eff$year) == 61L),
          all(eff$research_staff_lag == eff$faculty_lag + eff$fellows_lag + eff$phd_lag))
inputs_outputs_by_year <- do.call(rbind, lapply(names(io_vars), function(v) {
  total <- tapply(eff[[v]], eff$year, sum)
  med <- tapply(eff[[v]], eff$year, median)
  data.frame(variable = io_vars[[v]], universities_per_year = 61L,
             total_2021 = total[["2021"]], total_2022 = total[["2022"]], total_2023 = total[["2023"]],
             median_2021 = med[["2021"]], median_2022 = med[["2022"]], median_2023 = med[["2023"]],
             pct_change_total_2021_2023 = 100 * (total[["2023"]] / total[["2021"]] - 1))
}))

# Per-university medians over 2021-2023 of the frontier inputs and of the Farrell score
# (added 1 December 2026). Each column is a separate median of three annual values.
university_inputs <- aggregate(eff[, c("research_staff_lag", "faculty_lag", "fellows_lag", "phd_lag",
                                       "cost_real_lag", "efficiency_farrell", "efficiency")],
                               by = list(university = eff$id), FUN = median)
names(university_inputs) <- c("university", "median_research_staff", "median_faculty",
                              "median_fellows", "median_phd_students",
                              "median_cost_real_million_eur2020", "median_farrell",
                              "median_efficiency_inverse_farrell")
university_inputs$efficient_years <- as.integer(tapply(eff$efficient, eff$id, sum)[university_inputs$university])
stopifnot(nrow(university_inputs) == 61L,
          isTRUE(all.equal(university_inputs$median_efficiency_inverse_farrell,
                           quad$median_efficiency[match(university_inputs$university, quad$university)])))

# Keep full original precision in CSV exports. Formatting applies only to HTML.
tables <- list(sample_flow = flow, sample_descriptives = desc,
               sample_comparison = comparison, ols_results = ols,
               frontier_robustness = rob, university_quadrants = quad,
               quadrant_profiles = quadrant_profiles, efficiency_load = efficiency_load,
               efficiency_correlates = efficiency_correlates,
               inputs_outputs_by_year = inputs_outputs_by_year,
               university_inputs = university_inputs)
for (name in names(tables)) {
  write.csv(tables[[name]], file.path(tab_dir, paste0("table_15_", name, ".csv")),
            row.names = FALSE)
}

draw_asset <- function(name, draw) {
  for (format in c("png", "pdf")) {
    path <- file.path(fig_dir, paste0("fig_15_", name, ".", format))
    if (format == "png") {
      png(path, width = 2400, height = 1350, res = 180, pointsize = 12)
    } else {
      pdf(path, width = 40 / 3, height = 7.5, pointsize = 12, useDingbats = FALSE)
    }
    tryCatch({
      par(mar = c(4.5, 5, 3, 1.5), oma = c(3, 0, 2, 0), las = 1,
          col = "grey15", col.axis = "grey15", col.lab = "grey15", bty = "l")
      draw()
    }, finally = dev.off())
  }
}
footer <- function(lines) mtext(lines, side = 1, outer = TRUE,
                                line = seq_along(lines) - 0.2, cex = 0.8)

draw_asset("variation", function() {
  par(mfrow = c(1, 2), mar = c(5, 8, 3, 1))
  labels <- c("Total", "Between\nuniversities", "Within\nuniversities", "Net of university\nand year effects")
  pos <- 4:1
  plot(variation$sd, pos, xlim = c(0, max(variation$sd) * 1.25),
       ylim = c(0.6, 4.4), yaxt = "n", ylab = "", pch = c(19, 1, 0, 17), cex = 1.6,
       xlab = "Standard deviation of log(students / faculty)", main = "Dispersion of teaching load")
  axis(2, at = pos, labels = labels, tick = FALSE, cex.axis = 0.9)
  segments(0, pos, variation$sd, pos, col = "grey60")
  points(variation$sd, pos, pch = c(19, 1, 0, 17), cex = 1.6)
  text(variation$sd, pos, sprintf("%.3f", variation$sd), pos = 4, cex = 0.9)
  par(mar = c(5, 2, 3, 2))
  shares <- 100 * variation$share_of_total_ss
  plot(shares, pos, xlim = c(0, 120), ylim = c(0.6, 4.4), yaxt = "n", ylab = "",
       xlab = "Share of total sum of squares (%)", main = "Variation available within universities",
       pch = c(19, 1, 0, 17), cex = 1.6)
  segments(0, pos, shares, pos, col = "grey60")
  points(shares, pos, pch = c(19, 1, 0, 17), cex = 1.6)
  text(shares, pos, sprintf("%.1f%%", shares), pos = 4, cex = 0.9)
  mtext("Teaching-load variation | 60 universities, exposure years 2020-2022", outer = TRUE,
        side = 3, font = 2, cex = 1.2)
  footer(c("Between + within shares = 100%; the net-of-effects component is part of within variation.",
           "SDs use n - 1; the between SD is calculated across university means."))
})

draw_asset("efficiency_vs_load", function() {
  par(mar = c(4.5, 5, 5, 1.5), oma = c(4, 0, 0, 0))
  plot(eff$lag_log_teaching_load, eff$efficiency, type = "n", ylim = c(0, 1.06),
       xlab = "log(students / faculty), t-1", ylab = "Research efficiency: 1 / Farrell (1 = frontier)")
  title(main = paste0("Research efficiency and teaching load | pooled ", main_estimator, ", 2021-2023"),
        line = 3.4)
  segments(eff$lag_log_teaching_load, 1 / eff$ci95_high,
           eff$lag_log_teaching_load, 1 / eff$ci95_low, col = "grey70")
  points(eff$lag_log_teaching_load, eff$efficiency, pch = c(1, 2, 0)[match(eff$year, 2021:2023)])
  flagged <- eff$ap_potential_outlier
  points(eff$lag_log_teaching_load[flagged], eff$efficiency[flagged], pch = 4, cex = 1.4)
  # Legend above the plotting region, horizontal, outside the data.
  legend("bottom", inset = c(0, 1.01), xpd = TRUE, horiz = TRUE, bty = "n", cex = 0.85,
         legend = c("2021", "2022", "2023", "ap potential outlier", "95% subsampling interval"),
         pch = c(1, 2, 0, 4, NA), lty = c(NA, NA, NA, NA, 1),
         col = c(rep("grey15", 4), "grey70"))
  footer(c(paste0("183 university-years, 61 universities. Inputs: ", main_inputs_label,
                  ". Descriptive association; not an estimated causal effect."),
           paste("Intervals lie at or below the point: the", main_estimator, "estimate is biased towards efficiency; the interval is for the true score."),
           sprintf("Tests and subsampling treat repeated observations as independent; %d of %d intervals use a subsample size m < 10 (unstable).",
                   sum(eff$ci_unstable_m_lt_10), nrow(eff))))
})

draw_asset("robustness", function() {
  # Labels, estimators and the estimator-change footer come from table_13 (no hand-written list).
  k <- nrow(rob)
  short <- sub("^(R[0-9]+)\\. ", "\\1: ", rob$version)
  short[1] <- paste0("Main: pooled 2021-2023, ", main_inputs_short)
  labels <- paste0(short, " [", rob$estimator, "]")
  pos <- k:1
  estimator_pch <- c("DEA CRS" = 1, "DEA VRS" = 0, "FDH" = 17)
  estimator_shape <- c("DEA CRS" = "circle", "DEA VRS" = "square", "FDH" = "triangle")
  stopifnot(all(rob$estimator %in% names(estimator_pch)))
  symbols <- unname(estimator_pch[rob$estimator])
  symbols[1] <- 19
  x_range <- range(c(1, rob$median_farrell))
  # Padding on both sides: labels sit left of points below the main score, right otherwise.
  x_lim <- c(min(1, x_range[1]) - 0.12 * diff(x_range) - 0.02, x_range[2] + 0.12 * diff(x_range) + 0.02)
  layout(matrix(1:2, nrow = 1), widths = c(1.65, 1))
  par(mar = c(4.5, 22, 3, 1))
  plot(rob$median_farrell, pos, xlim = x_lim, ylim = c(0.6, k + 0.4),
       yaxt = "n", ylab = "", pch = symbols, cex = 1.3,
       xlab = "Median Farrell output score (1 = frontier)", main = "Frontier-specific scores")
  axis(2, at = pos, labels = labels, tick = FALSE, cex.axis = 0.72)
  abline(v = rob$median_farrell[1], lty = 2, col = "grey60")
  # Labels on the side away from the dashed main line, so the line never crosses them.
  text(rob$median_farrell, pos, sprintf("%.3f", rob$median_farrell),
       pos = ifelse(rob$median_farrell < rob$median_farrell[1], 2, 4), cex = 0.8)
  par(mar = c(4.5, 1.5, 3, 3))
  plot(rob$spearman_with_main, pos, xlim = c(min(0.75, min(rob$spearman_with_main) - 0.02), 1.07),
       ylim = c(0.6, k + 0.4), yaxt = "n", ylab = "", pch = symbols, cex = 1.3,
       xlab = "Spearman correlation with main scores", main = "Ranking stability")
  abline(v = 1, lty = 2, col = "grey60")
  text(rob$spearman_with_main, pos, sprintf("%.3f", rob$spearman_with_main), pos = 2, cex = 0.8)
  mtext("Robustness of the research frontier", outer = TRUE, side = 3, font = 2, cex = 1.2)
  changed <- sub("\\..*", "", rob$version[-1][rob$estimator[-1] != rob$estimator[1]])
  changed_estimators <- rob$estimator[-1][rob$estimator[-1] != rob$estimator[1]]
  # Symbol key built only from the estimators actually present in table_13.
  other_estimators <- unique(rob$estimator[-1])
  symbol_key <- paste0("Filled circle = main (", rob$estimator[1], "); ",
                       paste(sprintf("%s = %s", estimator_shape[other_estimators], other_estimators),
                             collapse = ", "), ".")
  change_text <- if (length(changed)) {
    paste0("Estimator differs from the main ", rob$estimator[1], " in: ",
           paste(sprintf("%s (%s)", changed, changed_estimators), collapse = ", "),
           ". Exclusions and extra inputs are sensitivity checks.")
  } else {
    paste0("All versions select the same estimator as the main frontier: ", rob$estimator[1], ".")
  }
  footer(c("Correlations use common university-years; score levels across different frontiers are not directly comparable.",
           paste(symbol_key, change_text)))
})

draw_asset("university_quadrants", function() {
  par(mar = c(4.5, 7, 5, 1.5))
  plot(quad$median_efficiency, quad$median_publications, log = "y",
       xlim = c(0, 1.08), ylim = c(min(quad$median_publications) / 2.5,
                                 max(quad$median_publications) * 2.5),
       pch = 1, cex = 1.1, yaxt = "n",
       xlab = "Median research efficiency, 2021-2023 (1 / Farrell; higher = more efficient)",
       ylab = "")
  title(main = "Research efficiency and publication volume | one point per university", line = 2.6)
  mtext("Median annual Scopus publications, 2021-2023 (log scale)", side = 2, line = 5, las = 0)
  ticks <- c(30, 100, 300, 1000, 3000, 10000)
  axis(2, at = ticks, labels = format(ticks, big.mark = ",", trim = TRUE))
  abline(v = x_mid, h = y_mid, lty = 2, col = "grey45")
  # Label four deterministic extrema: a small, reproducible selection, no rankings implied.
  chosen <- unique(c(which.min(quad$median_efficiency), which.max(quad$median_efficiency),
                     which.min(quad$median_publications), which.max(quad$median_publications)))
  label_pos <- ifelse(quad$median_efficiency[chosen] > x_mid, 2, 4)
  label_pos[chosen == which.max(quad$median_efficiency)] <- 4
  text(quad$median_efficiency[chosen], quad$median_publications[chosen],
       quad$university[chosen], pos = label_pos,
       offset = 0.65, cex = 0.8)
  mtext(sprintf("Median cutoffs: efficiency %.3f; publications %s", x_mid,
                format(y_mid, big.mark = ",", trim = TRUE)), side = 3, line = 0.2, cex = 0.85)
  footer(c("Medians of the three annual observations for each of 61 universities. Dashed lines: medians across universities.",
           "Descriptive quadrants, not university quality or causal effects. Scopus coverage differs across disciplines."))
})

# Readable tables and figure captions in a portable, generated HTML document.
escape_html <- function(x) {
  x <- gsub("&", "&amp;", as.character(x), fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}
html_table <- function(d) {
  d[] <- lapply(d, function(x) {
    if (is.numeric(x)) x <- format(x, digits = 6, trim = TRUE)
    x[is.na(x)] <- ""
    escape_html(x)
  })
  c("<div class='scroll'><table><thead><tr>",
    paste0("<th>", escape_html(names(d)), "</th>", collapse = ""), "</tr></thead><tbody>",
    apply(d, 1, function(row) paste0("<tr>", paste0("<td>", row, "</td>", collapse = ""), "</tr>")),
    "</tbody></table></div>")
}
titles <- c("Sample construction", "Descriptive statistics: OLS sample", "OLS and frontier samples",
            "OLS results: eight specifications", "Frontier robustness", "University quadrant data",
            "Quadrant profiles", "Efficiency and teaching load", "Efficiency correlates across universities",
            "Frontier inputs and outputs by year", "Frontier inputs and efficiency by university")
descriptive_caveat <- paste("Descriptive statistics across universities, not effects. p-values are indicative only:",
                            "observations are not independent (repeated university-years, estimated scores) and several comparisons are made.")
notes <- c(
  "Source: g4/07. Row losses are sequential; Siena Stranieri lacks 2018 field shares.",
  "Source: g4/07. 180 university-years, 60 universities. Costs in this table are nominal; the main frontier uses deflated costs.",
  "Source: g4/12. The frontier sample includes Siena Stranieri because field shares are not required.",
  paste("Source: g4/10. Outcome: log publications. SEs in parentheses: university-clustered HC1; 95% intervals use t with 59 degrees of freedom.",
        "All columns control for lagged log faculty and year effects. Column (7) uses regular students.",
        "Column (8) adds lagged log PhD students to (6) as a robustness check: PhD students may be a confounder or a mediator, so they are not in the main specification.",
        "Resources: columns with log current costs adjust for prior resources, because costs refer to the financial year t-1, which largely precedes enrolment for the academic year t-1/t.",
        "These observational estimates do not establish causality."),
  paste("Source: g4/13. Farrell scores >= 1; 1 is the frontier. Fast tests report decisions at 5%, not p-values.",
        paste0("Main inputs: ", main_inputs_label, "."),
        "Correlations use common observations; score levels from different frontiers are not directly comparable.",
        "R7 excludes Napoli L'Orientale, Siena Stranieri and Perugia Stranieri. R8 uses faculty, PhD students and costs as three inputs (more efficient units mechanically).",
        "R9 is the faculty-only frontier, the main version until 28 November 2026. Non-rejection does not prove the null."),
  "Source: g4/12. Each row aggregates three years by medians. Cutoffs are medians across universities; ties belong to the at-or-above group.",
  paste("Sources: g4/12 and the project panel copy written by g4/07 (2018 field shares). Per-university medians over 2021-2023, as for the quadrants; each cell is the median across the universities of the quadrant.",
        "Large = median publications at or above the median across universities; more efficient = median efficiency (1 / Farrell) at or above the median.",
        "Students per faculty, faculty, (fellows + PhD students) per faculty and deflated costs per research-staff member (thousand euro, 2020 prices) refer to t-1.",
        "Siena Stranieri has no 2018 field shares, so the share medians use the universities counted in n_with_field_shares.",
        descriptive_caveat),
  paste("Source: g4/12. Block (a): Spearman correlation between efficiency (1 / Farrell) and the lagged teaching load, pooled and by year, with asymptotic p-values.",
        "Block (b): median efficiency by quintile of the lagged teaching load (pooled 183 university-years; quantile breaks, lowest value included).",
        descriptive_caveat),
  paste("Sources: g4/12 and the project panel copy written by g4/07. Spearman correlations across universities between median efficiency 2021-2023 and the median lagged teaching load or the 2018 field shares (n = 60: Siena Stranieri has no shares).",
        "Field composition also affects Scopus coverage, so these correlations may partly reflect measurement.",
        descriptive_caveat),
  paste("Source: g4/12 (frontier sample: 183 university-years, 61 universities, including Siena Stranieri). Outcome year t = 2021-2023; publications refer to t, inputs to t-1.",
        "Current-management costs in million EUR, nominal and deflated to 2020 prices with the ISTAT NIC index. Percentage change of totals from 2021 to 2023.",
        "Descriptive statistics, not effects."),
  paste("Source: g4/12. Per-university medians over the three outcome years 2021-2023; each column is a separate median, so the medians need not come from the same year.",
        "Inputs refer to t-1; deflated costs in million EUR at 2020 prices. Farrell output scores >= 1 (1 = frontier); median efficiency = 1 / median Farrell, as in the quadrants.",
        "efficient_years counts the years on the estimated frontier. Descriptive, not university quality or causal effects.")
)
html <- c("<!doctype html><html lang='en'><meta charset='utf-8'>",
          "<title>PEA Group A - Final tables and figures</title>",
          "<style>body{font:16px Arial,sans-serif;max-width:1400px;margin:40px auto;padding:0 24px;color:#222}h1,h2{line-height:1.3}.scroll{overflow-x:auto}table{border-collapse:collapse;font-size:14px;width:100%}th,td{border-bottom:1px solid #ccc;padding:10px;text-align:left}th{background:#eee}img{width:100%;height:auto}p{line-height:1.6}@media print{h2{break-after:avoid}table{font-size:10px}}</style>",
          "<h1>Teaching pressure and research output</h1>",
          "<p>Presentation assets generated by g4/15 from existing results. No new estimation. Figures are available as 16:9 PNG and vector PDF.</p>")
for (i in seq_along(tables)) {
  html <- c(html, paste0("<h2>", titles[i], "</h2><p>", notes[i], "</p>"),
            html_table(tables[[i]]), paste0("<p><a href='table_15_", names(tables)[i], ".csv'>Download CSV</a></p>"))
}
for (name in c("variation", "efficiency_vs_load", "robustness", "university_quadrants")) {
  stem <- paste0("../figures/fig_15_", name)
  html <- c(html, paste0("<h2>", gsub("_", " ", name), "</h2><img src='", stem,
                         ".png' alt='", gsub("_", " ", name), "'><p><a href='", stem, ".pdf'>Vector PDF</a></p>"))
}
html <- c(html, "<h2>Conditional efficiency and teaching load (g4/14)</h2>",
          "<p>Idea B, simplified and descriptive version: ratio of conditional to unconditional Farrell scores against the lagged teaching load, with the separability test. Uniform window and global bandwidth; data-driven conditional bandwidths, smooth kernels and inference on the ratio are left as a future extension, as suggested by the instructor. Descriptive, not a causal effect.</p>",
          "<img src='../figures/fig_14_conditional_ratio.png' alt='Conditional efficiency ratio against teaching load'>",
          "<p><a href='../figures/fig_14_conditional_ratio.pdf'>Vector PDF</a> | <a href='table_14_summary.csv'>Summary by bandwidth</a> | <a href='table_14_conditional_efficiency.csv'>Scores by observation</a> | <a href='table_14_notes.csv'>Notes and limits</a></p>")
html <- c(html, "<h2>Causal diagram (g4/16)</h2>",
          "<p>Working assumptions, not estimated effects. Generated by g4/16 after this index.</p>",
          "<img src='../figures/fig_16_causal_dag.png' alt='Assumed causal diagram'>",
          "<p><a href='../figures/fig_16_causal_dag.pdf'>Vector PDF</a> | <a href='table_16_dag_edges.csv'>Edges and rationale</a> | <a href='table_16_dag_notes.csv'>Assumptions and limits</a></p>")
writeLines(c(html, "</html>"), file.path(tab_dir, "table_15_presentation.html"), useBytes = TRUE)
cat("15 completed: eleven CSV tables, HTML index and four figures (PNG + PDF); no new estimation.\n")
