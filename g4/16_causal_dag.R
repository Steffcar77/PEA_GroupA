# 16_causal_dag.R
# Group A, project 4. Assumed causal structure, not an estimated model.
# Run through run_all_g4.R, including its --presentation-only mode.
# Inputs:  none (nodes, edges and assumptions are written in this script).
# Outputs: output/tables/table_16_dag_nodes.csv, table_16_dag_edges.csv, table_16_dag_notes.csv;
#          output/figures/fig_16_causal_dag.png and .pdf
# Sources: project booklet pp. 1, 3, 5, 12; intervention and concerns in CLAUDE.md.
# Only reputation -> students / research was explicitly specified in the old notes.
# Other edges below make plausible working assumptions explicit for discussion.
# PhD students (added 28 November 2026, now in the research-staff input of g4/12): dashed
# "ambiguous" edges from reputation, size and students, and to publications; they may be a
# confounder or a mediator, so they are not a control of the main OLS specification.
# Prior reputation -> faculty (added 29 November 2026): hiring and promotions reflect prior research
# strength (booklet p. 3, Group 2 card, "Main threat"); this opens a further non-causal path
# load <- faculty <- reputation -> publications.
# Reference dates (revised 1 December 2026, ANVUR university indicator sheets; see
# table_07_data_notes): students S of t-1 = enrolment for academic year t-1/t, faculty F = staff
# on 31 December t-1, costs C = financial year t-1, publications Y = calendar year t. Costs of
# t-1 therefore largely precede the enrolment that defines the exposure: C is drawn as prior
# resources driven by baseline capacity (new edge size -> costs), and S -> C stays as a small
# residual channel (only the last months of the financial year follow enrolment).
# No additional package, model, random operation or adjustment-set claim.

fig_dir <- file.path("output", "figures")
tab_dir <- file.path("output", "tables")
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(tab_dir, showWarnings = FALSE, recursive = TRUE)

nodes <- data.frame(
  id = c("reputation", "field", "size", "students", "faculty", "load", "costs", "publications", "phd"),
  label = c("Prior reputation", "Field composition\n(2018 proxy)", "Prior institutional\nsize / capacity",
            "Students S\n(t-1)", "Faculty F\n(t-1; held fixed)", "Teaching load\nL = S / F (t-1)",
            "Current costs C\n(financial year t-1)", "Scopus publications Y\n(t)",
            "PhD students\n(t-1; role ambiguous)"),
  x = c(0.13, 0.13, 0.13, 0.42, 0.42, 0.67, 0.67, 0.90, 0.42),
  y = c(0.80, 0.50, 0.20, 0.80, 0.20, 0.73, 0.27, 0.50, 0.385),
  width = c(0.20, 0.20, 0.20, 0.17, 0.17, 0.19, 0.21, 0.19, 0.17),
  height = rep(0.13, 9),
  status = c("not directly observed", "observed proxy", "conceptual baseline capacity",
             "observed", "observed; initial capacity is an intervention assumption",
             "deterministic ratio, not an independently assigned treatment",
             "observed spending of financial year t-1, largely before enrolment for academic year t-1/t (prior resources)",
             "observed bibliometric outcome",
             "observed; possible confounder or mediator, part of the research-staff frontier input")
)
edges <- data.frame(
  from = c("reputation", "reputation", "field", "field", "size", "size",
           "students", "faculty", "faculty", "load", "students", "costs",
           "reputation", "size", "students", "phd", "reputation", "size"),
  to = c("students", "publications", "students", "publications", "students", "faculty",
         "load", "load", "publications", "publications", "costs", "publications",
         "phd", "phd", "phd", "publications", "faculty", "costs"),
  type = c(rep("assumed", 6), "definition", "definition", "assumed", "assumed", "timing", "assumed",
           rep("ambiguous", 4), "assumed", "assumed"),
  rationale = c(
    "Prior reputation can attract students (project card).",
    "Prior reputation / research strength can predict subsequent research (project card).",
    "Programme / field mix can influence enrolment; 2018 shares are an imperfect proxy.",
    "Field mix can influence research production and its bibliometric measurement.",
    "Baseline institutional capacity can influence enrolment.",
    "Baseline institutional capacity can influence faculty stock.",
    "S is the numerator of L = S/F; this is a deterministic definition.",
    "F is the denominator of L = S/F; this is a deterministic definition.",
    "Faculty supplies research capacity in addition to entering the ratio.",
    "Teaching demands may change time available for research; sign is not imposed.",
    "Possible fee/spending response to enrolment: only the last months of financial year t-1 follow enrolment for academic year t-1/t, so this residual channel is small.",
    "Spending may support research production; the measured category is broader than research spending.",
    "Prior reputation / research strength can attract PhD students and funding (confounding path).",
    "Baseline institutional capacity can determine the size of PhD programmes (confounding path).",
    "Mediator channel: more students -> more resources -> more PhD positions; timing and existence unverified.",
    "PhD students contribute to research output (co-authorship); part of the research-staff input of g4/12.",
    "Hiring and promotions reflect prior research strength (booklet p. 3, Group 2 card, main threat): reputation can raise faculty and so lower S/F.",
    "Baseline capacity determines current spending; costs of financial year t-1 largely precede enrolment for academic year t-1/t, so they are mostly prior resources (added 1 December 2026)."
  )
)

# A real DAG check: remove zero-indegree nodes until none remain. A remaining node
# would indicate an unintended directed cycle in the graph being delivered.
stopifnot(!anyDuplicated(nodes$id), all(edges$from %in% nodes$id), all(edges$to %in% nodes$id))
remaining <- nodes$id
while (length(remaining)) {
  incoming <- edges$to[edges$from %in% remaining & edges$to %in% remaining]
  roots <- setdiff(remaining, incoming)
  if (!length(roots)) stop("The proposed causal graph contains a directed cycle.")
  remaining <- setdiff(remaining, roots)
}
write.csv(nodes, file.path(tab_dir, "table_16_dag_nodes.csv"), row.names = FALSE)
write.csv(edges, file.path(tab_dir, "table_16_dag_edges.csv"), row.names = FALSE)
notes <- c(
  "Working DAG for an externally imposed increase in students at fixed initial faculty; arrows are assumptions, not estimated effects.",
  "Reference dates (ANVUR university indicator sheets; table_07_data_notes): students S of t-1 = enrolment for academic year t-1/t; faculty F = staff on 31 December t-1; costs C = financial year t-1 (January-December); publications Y = calendar year t. Costs therefore largely precede the enrolment that defines the exposure.",
  "C mostly measures prior resources: baseline capacity drives both C and S (size -> C, size -> S). The dashed S -> C arrow is a small residual channel, because only the last months of the financial year follow enrolment.",
  "Without cost control the regression does not adjust for prior resources; with cost control it adjusts for prior resources (mostly a pre-exposure common-cause path). Neither regression identifies the effect of more students at fixed faculty without additional assumptions.",
  "L = S/F is deterministic. Changing students at fixed faculty differs from reducing faculty; do not interpret an independent intervention on the ratio without specifying its source.",
  "Prior reputation and institutional capacity are conceptual common causes, not new regressors. University effects cannot guarantee removal of time-varying confounding.",
  "PhD students have an ambiguous role: a confounder if reputation or capacity drive both PhD programmes and publications, a mediator if more students bring resources and PhD positions (dashed S -> PhD). Controlling for them could remove part of the effect of interest, so they are not in the main OLS specification (only in column (8) of g4/10); they enter the frontier as part of research capacity (g4/12).",
  "Prior reputation -> faculty: hiring and promotions depend on prior research strength (booklet, Group 2 card on fixed-term researchers, main threat). If reputation raises the faculty stock, research success can lower the student-faculty ratio: load <- faculty <- reputation -> publications is a further non-causal path between teaching load and publications.",
  "The diagram is deliberately incomplete: student quality, programme changes, staff responses and common year shocks may add paths. No sufficient adjustment set is claimed.",
  "Source: docs/VQR_Ten_Group_Projects.pdf, pp. 1, 3, 5 and 12; working assumptions documented in CLAUDE.md."
)
write.csv(data.frame(note = notes), file.path(tab_dir, "table_16_dag_notes.csv"), row.names = FALSE)

# Short routes avoid crossing boxes. Crossings without a node are not junctions.
draw_dag <- function() {
  par(mar = c(0, 0, 0, 0), xpd = NA)
  plot.new()
  plot.window(xlim = c(0, 1.02), ylim = c(-0.29, 1.11), xaxs = "i", yaxs = "i")
  text(0.51, 1.065, "Teaching demand and research: an assumed causal diagram", font = 2, cex = 1.35)
  text(0.51, 1.015, "Intervention: more students at fixed initial faculty | Outcome: publications in year t", cex = 0.92)
  for (i in seq_len(nrow(edges))) {
    a <- nodes[match(edges$from[i], nodes$id), ]
    b <- nodes[match(edges$to[i], nodes$id), ]
    route <- switch(paste(edges$from[i], edges$to[i], sep = ":"),
      "reputation:publications" = rbind(c(a$x, a$y + a$height / 2), c(a$x, 0.94),
                                          c(b$x, 0.94), c(b$x, b$y + b$height / 2)),
      "faculty:publications" = rbind(c(a$x, a$y - a$height / 2), c(a$x, 0.08),
                                      c(b$x, 0.08), c(b$x, b$y - b$height / 2)),
      "size:students" = rbind(c(a$x + a$width / 2, a$y + 0.025), c(0.28, 0.34),
                                c(0.28, 0.70), c(b$x - b$width / 2, b$y - 0.025)),
      "students:phd" = rbind(c(a$x, a$y - a$height / 2), c(b$x, b$y + b$height / 2)),
      "reputation:phd" = rbind(c(a$x + a$width / 2, a$y - 0.04), c(b$x - b$width / 2, b$y + 0.03)),
      "size:phd" = rbind(c(a$x + a$width / 2, a$y + 0.04), c(b$x - b$width / 2, b$y - 0.03)),
      "reputation:faculty" = rbind(c(a$x + a$width / 2, a$y - 0.025), c(b$x - b$width / 2, b$y + 0.035)),
      # Below the faculty box, so the new edge never crosses a node.
      "size:costs" = rbind(c(a$x + 0.05, a$y - a$height / 2), c(a$x + 0.05, 0.045),
                           c(b$x - 0.05, 0.045), c(b$x - 0.05, b$y - b$height / 2)),
      rbind(c(a$x + a$width / 2, a$y), c(b$x - b$width / 2, b$y))
    )
    lty <- switch(edges$type[i], assumed = 1, definition = 3, timing = 2, ambiguous = 2)
    lwd <- if (edges$from[i] == "load") 2.5 else 1.2
    lines(route, lty = lty, lwd = lwd, col = "grey30")
    n <- nrow(route)
    arrows(route[n - 1, 1], route[n - 1, 2], route[n, 1], route[n, 2],
           length = 0.09, angle = 22, lty = lty, lwd = lwd, col = "grey30")
  }
  for (i in seq_len(nrow(nodes))) {
    n <- nodes[i, ]
    rect(n$x - n$width / 2, n$y - n$height / 2, n$x + n$width / 2, n$y + n$height / 2,
         col = if (n$id %in% c("load", "publications")) "grey92" else "white",
         border = "grey20", lwd = if (n$id == "load") 2 else 1)
    text(n$x, n$y, n$label, cex = 0.9)
  }
  legend(0.04, 0.025, legend = c("Assumed causal link (no sign imposed)", "Definition of S/F",
                                 "Possible mediation or confounding: role / timing unverified"),
         lty = c(1, 3, 2), lwd = 1.2, bty = "n", cex = 0.8, ncol = 3, x.intersp = 0.6)
  text(0.51, -0.085, "Dates: S = enrolment for academic year t-1/t; F = faculty on 31 December t-1; C = financial year t-1, largely before that enrolment.", cex = 0.88)
  text(0.51, -0.14, "C therefore mostly measures prior resources driven by capacity; S -> C is a small residual channel. A cost control adjusts for prior resources.", cex = 0.84)
  text(0.51, -0.195, "Student quality, staff responses and year shocks may add paths. This diagram does not establish causal identification.", cex = 0.84)
}
for (format in c("png", "pdf")) {
  path <- file.path(fig_dir, paste0("fig_16_causal_dag.", format))
  if (format == "png") png(path, width = 2400, height = 1350, res = 180, pointsize = 12)
  else pdf(path, width = 40 / 3, height = 7.5, pointsize = 12, useDingbats = FALSE)
  tryCatch(draw_dag(), finally = dev.off())
}
cat("16 completed: DAG validated as acyclic; PNG, PDF, node/edge tables and assumptions written.\n")
