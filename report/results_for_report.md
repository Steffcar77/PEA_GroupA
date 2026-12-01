# Results for the report (Group A, project 4)

Compiled from the outputs of the final run of 29/11/2026 (`run_all_g4.R` with RUN_SENSITIVITY = TRUE, `output/sessionInfo.txt` 17:26; R 4.5.3, sfa 1.2.0, FEAR 5.0), checked against the run of 1/12/2026 17:50 (deviation 18: new descriptive tables and labels; every table of the 29/11 run is otherwise byte-identical). Every number is copied from the output file named next to it, or counted directly in it (counts, medians and ranks of the rows of that table); numbers in the sentences to adapt restate those listed with their source in the same section. No number is estimated here.

**Numbers frozen; visual analytics (Section 5) to be added after 1 December.**

How to use this file: each section gives sentences to adapt, the numbers with the output file they come from, and the figure and table to insert. All paths are relative to PEA_GroupA. Tables are in `output/tables/`, figures in `output/figures/` (PDF for the report, PNG for slides), kit results in `output/template_run/`. Every estimate is an association; none is a causal effect.

## 3.2 Data and sample

**Sentences to adapt.** The data are the instructor's workbook Dataset_V3.xlsx (61 Italian universities, 2020-2023), with Scopus publications as the outcome. The teaching load is log(enrolled students / faculty) measured in the previous year, so the analysis uses outcomes for 2021-2023 and exposures for 2020-2022. Blank and N.A. cells are kept as missing, never recoded as zero. The regression sample loses Siena Stranieri, which lacks the 2018 field shares; the frontier does not need them and keeps all 61 universities. A smaller observed sample is not the whole university system.

**Numbers.**
- Teaching panel: 244 rows, 61 universities, 2020-2023 (`table_sample_flow.csv`).
- Rows with a lagged teaching load: 183 (61 universities, 2021-2023; 61 rows of 2020 dropped because 2019 is not observed) (`table_sample_flow.csv`).
- Regression sample (OLS and SFA of 06): 180 rows, 60 universities; dropped: Siena Stranieri (3 rows, no 2018 field shares) (`table_sample_flow.csv`).
- Frontier sample: 183 university-years, 61 universities (`table_12_sample_comparison.csv`).
- Missing values 2020-2023: 0 missing and 0 zeros in faculty, fellows, phd, students, graduates, current_management, publications; the only gaps are the 2018 field shares of 1 university (Siena Stranieri; 3 shares x 4 years = 12 cells), and the 8 zeros are a medicine share of 0 for 2 universities (`table_missing_values.csv`).
- ADJUNCT FACULTY: 61 of 61 values are 0 in 2023 and none in 2020-2022; set to NA in the group copy, used in no estimate (`table_adjunct_check.csv`).
- Medians of the regression sample (180 university-years): publications 2256.5; enrolled students (t-1) 21189; faculty (t-1) 712.5; students per faculty member 28.51 (range 13.84-57.99); research fellows 144.5; PhD students 355; current-management costs 52.00 million EUR nominal (`table_sample_descriptives.csv`).
- PhD students: complete and never zero; median 328 (2020) -> 422 (2023), +28.7%; they amount to 2.0% of enrolled students at the median (0.7%-5.5%) but are not part of them: the ANVUR indicator of enrolled students (iC00d) counts L, LMCU and LM programmes only (`table_07_data_notes.csv`).
- Reference dates (ANVUR university indicator sheets, checked for Tuscia and Iuav): enrolled students of year y = academic year y/y+1; faculty = in service on 31 December of y; current costs = financial year y; publications = calendar year y. The exposure in t-1 therefore combines enrolment for academic year t-1/t with faculty on 31 December t-1, and costs of t-1 largely precede that enrolment (`table_07_data_notes.csv`).
- Frontier inputs and outputs by outcome year (totals, medians, % change of totals 2021-2023) (`table_15_inputs_outputs_by_year.csv`); per-university medians of the frontier inputs and of the Farrell score (`table_15_university_inputs.csv`).
- Data notes to verify at the source: Perugia Stranieri faculty 55 -> 69 between 2021 and 2022 (+25.5%); Molise current-management costs jump +38.1% in 2022 (`table_07_data_notes.csv`).

**Table.** `output/tables/table_15_sample_flow.csv` - *Table X. Sample construction: rows and universities kept at each restriction (sequential).* Add `output/tables/table_15_sample_descriptives.csv` - *Table X. Descriptive statistics of the regression sample (180 university-years, 60 universities; costs nominal).*

## 3.3 Causal diagram

**Sentences to adapt.** The diagram states working assumptions for an externally imposed increase in enrolled students at fixed initial faculty; arrows are assumptions, not estimated effects. Prior reputation and institutional capacity are conceptual common causes of enrolment and research. Prior reputation may also raise the faculty stock, because hiring and promotions reflect prior research strength (booklet, Group 2 card): research success can then lower the student-faculty ratio, a further non-causal path between the teaching load and publications. The teaching load is a deterministic ratio of students and faculty, so an intervention on the ratio must specify its source. Current costs refer to the financial year t-1, which largely precedes enrolment for the academic year t-1/t: they mostly measure prior resources driven by institutional capacity, and a spending response to the new students can only be a small residual channel. PhD students may be mediators or confounders. No sufficient adjustment set is claimed.

**Numbers.** 9 nodes and 18 edges: 4 ambiguous, 11 assumed, 2 definition, 1 timing (`table_16_dag_nodes.csv`, `table_16_dag_edges.csv`); 10 assumption notes (`table_16_dag_notes.csv`). The script checks that the graph is acyclic.

**Figure.** `output/figures/fig_16_causal_dag.pdf` - *Figure X. Assumed causal diagram for more students at fixed initial faculty. Solid: assumed links (no sign imposed); dotted: definition of S/F; dashed: possible mediation or confounding with unverified timing. Assumptions, not estimates.*

## 3.4 Randomised simulation

**Sentences to adapt.** The instructor's simulation assigns a binary support at random to 2000 simulated producers (seed 20261023, `template/00_simulated_causality.R`). In example A support shifts the frontier by a known amount; in example B it only scales inefficiency. Because support is randomised, the comparison of supported and unsupported units has a causal interpretation that our observational data do not have. The frontier models recover the true parameters approximately; OLS recovers the change in mean log output, not the location of the effect.

**Numbers** (`table_07_simulation.csv`, read by g4/07 from `output/template_run/results_simulation_fits.rds` and `results_simulation_truth.csv`; all parameters with true value, estimate, SE and optimizer code):
- Example A (frontier shift, true value 0.12): NHN estimate 0.118 (SE 0.012); OLS estimate 0.108 (SE 0.014).
- Example B (inefficiency scale, true log-scale change -0.4): NHN_Z coefficient on support in the scale equation -0.353 (SE 0.040; optimizer code 52, the kit restarts from the first fit). OLS estimate of the change in mean log output 0.110 (SE 0.012) against the true 0.118.

**Table.** `output/tables/table_07_simulation.csv` - *Table X. Randomised simulation (n = 2000): true parameters, estimates, standard errors and optimizer codes (instructor's script 00_simulated_causality.R). NHN_Z ends with optimizer code 52: estimates close to the true values, but convergence is not certified.*

## 3.5 Variation in the teaching load

**Sentences to adapt.** The teaching load varies almost only between universities: most of its variation is a permanent difference across institutions, and very little is left once university and year effects are removed. In 2020-2022 the ratio fell more often than it rose, mostly because faculty grew. The observed analogue of the intervention - more students with faculty unchanged - is rare. Within-university comparisons therefore rest on a small amount of variation.

**Numbers.**
- SD of log(students/faculty): total 0.229; between universities 0.223 (93.8% of the sum of squares); within 0.057 (6.2%); net of university and year effects 0.037 (2.6%) (`table_08_ratio_sd.csv`).
- Median students per faculty member: 2020 29.38, 2021 29.07, 2022 27.50 (`table_08_ratio_by_year.csv`).
- Year-on-year changes 2020-2022: the ratio rose in 17 of 120; faculty rose in 100 of 120, and in 56 students fell while faculty rose (`table_09_change_sources.csv`).
- Share of the variance of dlog(S/F) due to students / faculty, pooled raw changes: 0.415 / 0.585; levels net of university and year effects: 0.583 / 0.417 (`table_09_decomposition.csv`).
- More students at fixed faculty (dlog S > 0, |dlog F| <= 0.01): 4 of 120 changes (exactly unchanged faculty: 1; within +/-2%: 9) (`table_09_fixed_faculty.csv`).

**Figure.** `output/figures/fig_15_variation.pdf` - *Figure X. Variation of the teaching load, 60 universities, exposure years 2020-2022: standard deviations and shares of the sum of squares between and within universities.* Optional: `output/figures/fig_09_change_sources.png` - *Figure X. Changes in log students against changes in log faculty, 2020-2022; above the dashed line the ratio rises.*
**Table.** `output/tables/table_09_fixed_faculty.csv` - *Table X. Observed cases of more students at (almost) fixed faculty.*

## 3.6 Association benchmark (OLS and SFA)

**Sentences to adapt.** Without university effects the association between the lagged teaching load and log publications is negative with year effects only and positive once 2018 field shares are added; with university and year effects it is close to zero and very imprecise. Adding current costs, which mostly adjusts for prior resources (costs of financial year t-1 largely precede enrolment for academic year t-1/t; row "Resources" of the table), changes the estimates by less than their standard errors. These are associations: the within-university estimate rests on little variation and does not identify an effect. In the stochastic frontier, the model with the load in the frontier is numerically unstable and is reported only as a diagnostic; in the scale equation the load is associated with more inefficiency, but the university-clustered standard error is large.

**Numbers** (load coefficient, university-clustered SE, 95% CI; 180 university-years, 60 universities) (`table_10_ols_long.csv`):
- Column (1): -0.366 (0.479; -1.33 to 0.59).
- Column (2): -0.493 (0.468; -1.43 to 0.44).
- Column (3): 0.167 (0.090; -0.01 to 0.35).
- Column (4): 0.142 (0.087; -0.03 to 0.31).
- Column (5): 0.005 (0.345; -0.69 to 0.70).
- Column (6): 0.011 (0.350; -0.69 to 0.71), identical to the kit's 06 estimate 0.011 (0.350) (`output/template_run/results_group_04_mean_coefficients.csv`).
- Column (7): 0.118 (0.270; -0.42 to 0.66).
- Column (8): -0.077 (0.333; -0.74 to 0.59); lagged log PhD students 0.141 (0.100).
- Within R-squared of column (6): 0.080 (`table_10_ols_long.csv`).
- NHN with the load in the frontier (06): load -0.084, lambda 9.37, Hessian not positive definite (minimum eigenvalue -0.008) (`output/template_run/results_group_04_sfa_coefficients.csv`, `output/template_run/results_group_04_sfa_diagnostics.csv`). Across 32 starting values, 23 end at the boundary; the profile log-likelihood rises monotonically from 37.56 to 47.85 towards sigma_v -> 0; OLS residual skewness +0.150 (`table_11_nhn_starts.csv`, `table_11_nhn_profile.csv`, `table_11_notes.csv`). Diagnostic only; its frontier coefficients are not reported.
- NHN_Z (load in log sigma_u), our refit: 0.491 (cluster SE 0.537, p = 0.36), log-likelihood 44.856; kit solution of 06: 0.416 (log-likelihood 44.742, for comparison only) (`table_11_sfa_cluster_se.csv`).
- NHN_Z frontier elasticities (refit): faculty 0.717 (0.094), costs 0.302 (0.072), sum 1.020 (0.026); labour input = faculty only (`table_11_nhn_z_returns_to_scale.csv`).

**Table.** `output/tables/table_15_ols_results.csv` - *Table X. OLS of log publications (t) on the lagged teaching load. University-clustered HC1 SEs in parentheses; 95% intervals with t(59). Columns (1)-(6) main; (7) regular students; (8) adds lagged log PhD students (robustness). Associations, not causal effects.* Appendix: `output/figures/fig_11_nhn_starts.png` - *Figure X. NHN with the load in the frontier: log-likelihood by starting value and profile towards sigma_v -> 0 (diagnostic of a boundary problem).*

## 3.7 What a causal design would require

**Sentences to adapt.** The data contain no externally assigned change in teaching demand, and the within-university variation of the load is small. A causal design would need a documented source of variation in enrolment at fixed initial staff, together with evidence that its allocation is unrelated to research prospects. Several data gaps must also be closed before the descriptive results can be trusted. We therefore end with a precise data request rather than a causal estimate.

**Data request** (from `report/note_for_professor.md`, Section 6):
- admissions caps by programme and year, decision and announcement dates, allocation rules, enrolment and initial staff; a cap change is a candidate source of variation only after showing that its allocation is independent of research prospects and documenting fee, funding and student-composition responses;
- extraordinary hiring plans as an alternative staff / teaching-relief intervention, with plan-specific allocations, dates, eligibility and the full allocation rule;
- Scopus coverage check for the three humanities universities: AF-ID affiliation coverage, document filters, extraction dates, coverage of Italian-language monographs;
- source verification of the 2023 ADJUNCT FACULTY values (61 of 61 are 0; `table_adjunct_check.csv`);
- teaching hours per faculty member (course catalogues) instead of students per faculty, and department-level output including books (institutional repositories).

## 4.1 Production model

**Sentences to adapt.** The research-only frontier uses one output, Scopus publications in year t, and two inputs measured in t-1: research staff (faculty, research fellows and PhD students) and current-management costs deflated to 2020 euros with the ISTAT consumer price index. PhD students enter the labour input following the instructor's indication of 27 November; the exposure remains students per faculty member, because it measures teaching. One aggregated labour input keeps the dimension low (p + q = 3) for 183 observations. The frontier pools 2021-2023, so each university appears three times.

**Numbers.**
- 183 university-years, 61 universities (`table_12_efficiency.csv`); one aggregated labour input, p + q = 3 (`table_12_notes.csv`).
- Medians (t-1; medians do not add up): research staff 1260; faculty 709; fellows 143; PhD students 349; median deflated costs 50.71 million EUR (2020 prices) (`table_12_efficiency.csv`).
- Totals of the 61 universities, outcome year 2021 -> 2023 (inputs in t-1): publications 169,251 -> 172,260 (+1.8%); faculty 52,029 -> 56,603 (+8.8%); research fellows +2.8%; PhD students 29,534 -> 37,783 (+27.9%); research staff 95,923 -> 109,153 (+13.8%); current-management costs +36.4% nominal, +23.7% deflated (`table_15_inputs_outputs_by_year.csv`, which also gives the yearly medians). Per-university medians of the inputs and of the Farrell score: `table_15_university_inputs.csv`.
- Deflator (NIC, whole nation, annual mean, 2015 = 100): 2020 102.7, 2021 104.7, 2022 113.2; cost x NIC_2020 / NIC_t (`data/istat_nic_annual_2020_2022.csv`).

## 4.3 Tests

**Sentences to adapt.** The estimator was chosen with a rule fixed before seeing the results: if convexity is not rejected, DEA (with constant returns if they are not rejected), otherwise FDH, at the 5% level. Neither convexity nor constant returns to scale is rejected at any conventional level, so the rule selects DEA with constant returns. Non-rejection is not evidence that the hypotheses are true. A bootstrap convexity test, reported for information only, also does not reject.

**Numbers.**
- H0: convex technology (test.convexity.fast): not rejected at 10%, not rejected at 5%, not rejected at 1% (NSPLIT = 1000) (`table_12_tests.csv`).
- H0: constant returns to scale (test.rts.fast, CONVEXITY = TRUE): not rejected at 10%, not rejected at 5%, not rejected at 1% (NSPLIT = 1000) (`table_12_tests.csv`).
- Estimator selected: DEA, constant returns to scale (RTS = 3) (`table_12_efficiency_summary.csv`).
- Bootstrap convexity test (NSPLIT = 10, NREP = 1000): p = 0.851 (mean statistic) and 0.363 (Kolmogorov-Smirnov) (`table_13_bootstrap_tests.csv`).

**Table.** `output/tables/table_12_tests.csv` - *Table X. Fast tests of convexity and constant returns to scale (1000 sample splits; decisions at 10/5/1%, not p-values).*

## 4.4 Outliers and inference

**Sentences to adapt.** The ap diagnostic flags as potential outliers the largest universities, which define the frontier in the upper part of the data; the main analysis keeps every observation and the version without them is a robustness check. Confidence intervals come from subsampling with the subsample size chosen for each observation. The intervals lie above the estimated Farrell scores (at or below the points on the 1/Farrell axis of the figure) because DEA is biased towards efficiency and the intervals refer to the true score. About a quarter of the intervals use very small subsamples and should be read with caution. Tests and intervals treat the three observations of each university as independent, which they are not.

**Numbers.**
- ap potential outliers: 13 university-years of 6 universities (Roma La Sapienza, Bologna, Milano, Torino, Padova, Milano Politecnico) (`table_12_outliers.csv`); largest separation gaps at 3 and 4 deletions (0.068 and 0.041) (`table_12_ap_r0.csv`).
- Subsample size m chosen per observation: median 15, range 4-34 (`table_12_subsample_sizes.csv`).
- Unstable intervals (m < 10): 51 of 183 (2021: 16, 2022: 18, 2023: 17) (`table_12_efficiency_summary.csv`); 31 universities, of which 4 in all three years (Calabria, Catanzaro, Insubria, Verona) (`table_12_notes.csv`).
- Median width of the 95% intervals: 0.086 (2021: 0.080, 2022: 0.087, 2023: 0.090) (`table_12_efficiency_summary.csv`); lower bound >= estimate in 183 of 183 (`table_12_efficiency.csv`).

**Figure.** `output/figures/fig_12_ap_plot.png` (appendix) - *Figure X. Wilson's ap outlier diagnostic: log-ratios by number of deleted observations.*

## 4.5 Results

**Sentences to adapt.** Median research-only inefficiency is moderate: at the median, publications could be about 39% higher with the same inputs, relative to the best practice observed in the pooled sample (median Farrell score 1.388, `table_12_efficiency_summary.csv`). Only a few university-years define the frontier, all in 2021. In the pooled frontier the median worsens from 2021 to 2023, but the worsening largely disappears when each year has its own frontier (Section 4.6), consistent with a shift common to all universities, such as incomplete indexing of recent publications. Median efficiency is slightly higher in the middle quintiles of the teaching load than at the two ends, but the rank correlation with the load is close to zero, pooled and in each year: a descriptive comparison, not an effect of the load. The three humanities universities have by far the lowest scores. Across universities, efficiency goes with field composition more than with the teaching load: it is higher where the 2018 medicine share is higher and lower where the social sciences and humanities share is higher. This may reflect publication practices and Scopus coverage that differ by discipline, so it is not evidence that field composition causes efficiency; with field shares fixed in 2018, the university effects of the OLS already absorb them.

**Numbers.**
- Median Farrell output score: 2021 1.283, 2022 1.404, 2023 1.470; pooled 1.388 (mean 2.062) (`table_12_efficiency_summary.csv`).
- Efficient university-years: 4 of 183 (2.2%): Foggia 2021, Insubria 2021, L'Aquila 2021, Molise 2021 (`table_12_efficiency.csv`).
- Median Farrell score of the humanities universities: Napoli L'Orientale 21.38, Siena Stranieri 13.07, Perugia Stranieri 4.76 (`table_12_efficiency.csv`).
- University quadrants (median efficiency 1/Farrell over 2021-2023 vs median publications; cutoffs 0.712 and 2,250): both at or above 19; efficiency at or above, publications below 12; efficiency below, publications at or above 12; both below 18 (`table_15_university_quadrants.csv`).
- Quadrant profiles (medians across universities of the per-university medians 2021-2023; S/F, staff and costs in t-1; publications rounded): Large, more efficient (19): efficiency 0.784, publications 3,596, S/F 27.5, (fellows + PhD)/faculty 0.85, cost per research-staff member 37.5 thousand euro, medicine share 0.183, engineering/physics 0.309, social sciences/humanities 0.097; Small, more efficient (12): efficiency 0.880, publications 1,281, S/F 31.0, (fellows + PhD)/faculty 0.75, cost per research-staff member 28.0 thousand euro, medicine share 0.183, engineering/physics 0.312, social sciences/humanities 0.111; Large, less efficient (12): efficiency 0.691, publications 3,845, S/F 31.3, (fellows + PhD)/faculty 0.98, cost per research-staff member 38.7 thousand euro, medicine share 0.184, engineering/physics 0.287, social sciences/humanities 0.112; Small, less efficient (18): efficiency 0.567, publications 701, S/F 28.3, (fellows + PhD)/faculty 0.66, cost per research-staff member 30.7 thousand euro, medicine share 0.036, engineering/physics 0.200, social sciences/humanities 0.151; All universities (61): efficiency 0.712, publications 2,250, S/F 28.5, (fellows + PhD)/faculty 0.77, cost per research-staff member 35.0 thousand euro, medicine share 0.161, engineering/physics 0.290, social sciences/humanities 0.113 (`table_15_quadrant_profiles.csv`). Siena Stranieri (Small, less efficient) has no 2018 field shares.
- Spearman correlation between efficiency (1/Farrell) and the lagged teaching load: Pooled 2021-2023 -0.037 (p = 0.62, n = 183); 2021 -0.151 (p = 0.25, n = 61); 2022 -0.053 (p = 0.69, n = 61); 2023 -0.054 (p = 0.68, n = 61). Median efficiency by load quintile (pooled), Q1 to Q5: 0.696 / 0.744 / 0.736 / 0.728 / 0.698 (`table_15_efficiency_load.csv`).
- Spearman correlations across universities with median efficiency: Lagged teaching load, log(students / faculty) -0.08 (n = 61, p = 0.54); Medicine share, 2018 +0.46 (n = 60, p < 0.001); Engineering / physics share, 2018 +0.08 (n = 60, p = 0.56); Social sciences / humanities share, 2018 -0.54 (n = 60, p < 0.001) (`table_15_efficiency_correlates.csv`). Descriptive statistics, not effects; p-values are indicative only (observations not independent, multiple comparisons).

**Figure.** `output/figures/fig_15_efficiency_vs_load.pdf` - *Figure X. Research-only efficiency (1/Farrell) against the lagged teaching load, pooled DEA CRS 2021-2023, with 95% subsampling intervals and ap potential outliers. Descriptive association, not a causal effect.* Optional: `output/figures/fig_15_university_quadrants.pdf` - *Figure X. Median efficiency and publication volume, one point per university; quadrants are descriptive, not quality rankings.*
**Table.** `output/tables/table_12_efficiency_summary.csv` - *Table X. Efficiency summary by year and pooled (n, efficient units, mean and median Farrell scores, median interval width, unstable intervals).* Optional: `output/tables/table_15_quadrant_profiles.csv`, `table_15_efficiency_load.csv` and `table_15_efficiency_correlates.csv` - *Table X. Descriptive profiles of the quadrants and rank correlations of efficiency with the teaching load and the 2018 field shares (descriptive, not effects).*

## 4.6 Robustness (R1-R9)

**Sentences to adapt.** Each variant re-applies the same test-based estimator rule. One frontier per year, nominal costs, faculty plus fellows and dropping the ap outliers leave the rankings almost unchanged. Separate inputs (R8) or the faculty-only labour input of the earlier main version (R9) move the rankings more; a read-only check (project diary, 28 November) relates the R9 changes mainly to the number of fellows and PhD students per faculty member. Without the three humanities universities convexity is rejected and the rule switches to FDH, which places more than a third of the sample on the frontier: this is presented as a measurement limit, not as a better specification.

**Numbers** (estimator; median Farrell; efficient units; Spearman correlation with the main scores) (`table_13_robustness_summary.csv`):
- Main (g4/12): pooled 2021-2023, research staff + deflated costs [183 rows, 61 universities]: DEA CRS; 1.388; 4 (2.2%); 1.000.
- R1. Frontier 2021 only [61 rows, 61 universities]: DEA CRS; 1.283; 4 (6.6%); 1.000.
- R2. Frontier 2022 only [61 rows, 61 universities]: DEA CRS; 1.286; 5 (8.2%); 0.994.
- R3. Frontier 2023 only [61 rows, 61 universities]: DEA CRS; 1.269; 3 (4.9%); 0.995.
- R4. Nominal costs [183 rows, 61 universities]: DEA CRS; 1.418; 4 (2.2%); 0.997.
- R5. Faculty + fellows [183 rows, 61 universities]: DEA CRS; 1.332; 4 (2.2%); 0.954.
- R6. Without ap potential outliers [170 rows, 58 universities]: DEA CRS; 1.377; 4 (2.4%); 1.000.
- R7. Without 3 humanities universities [174 rows, 58 universities]: FDH; 1.040; 65 (37.4%); 0.830.
- R8. Faculty, PhD students and costs as three inputs [183 rows, 61 universities]: DEA CRS; 1.293; 6 (3.3%); 0.890.
- R9. Faculty only (main until 28 Nov 2026) [183 rows, 61 universities]: DEA CRS; 1.310; 3 (1.6%); 0.838.

**Figure.** `output/figures/fig_15_robustness.pdf` - *Figure X. Robustness of the research frontier: median Farrell scores (levels are frontier-specific) and Spearman rank correlation with the main scores. Triangle = FDH.*
**Table.** `output/tables/table_15_frontier_robustness.csv` - *Table X. Robustness versions, estimator chosen by the same test rule, median score, efficient units and rank correlation with the main version.*

## 4.7 Conditional efficiency (simplified, descriptive)

**Sentences to adapt.** As a simplified and descriptive version of idea B, we compare each university-year with a reference set of observations with a similar teaching load (a uniform window on Z), using the same DEA CRS estimator. In the output orientation the ratio R(x,y|z) = lambda(x,y|z)/lambda(x,y) <= 1 measures the local shift of the frontier due to Z (Badin, Daraio and Simar, 2012). The ratio is about one in the middle of the load distribution and falls at both ends, largely because the windows there contain few universities (a boundary effect); with a wider bandwidth the curve is almost flat. The separability test does not reject that the frontier is the same for all levels of the load. A full implementation with data-driven conditional bandwidths, smooth kernels and inference on the ratio is left as a future extension, as suggested by the instructor.

**Numbers.**
- Bandwidth: Sheather-Jones = 0.0803 (standard deviation of the kernel), half-width sqrt(5) x bw = 0.1796, expanded by 1 + n^(-1/(p+q)) = 1.1761: main h = 0.211; sensitivity h x 0.5 = 0.106 and h x 2 = 0.422 (`table_14_notes.csv`, `table_14_summary.csv`).
- h x 0.5: mean neighbours 49.0, mean other universities 22.9; < 10 neighbours 8, < 5 other universities 8; median R 0.943; conditional score = 1 in 8.2%; smooth curve at the 10th / 50th / 90th percentile of Z: 0.879 / 0.966 / 0.916 (`table_14_summary.csv`).
- h (main): mean neighbours 91.7, mean other universities 36.0; < 10 neighbours 5, < 5 other universities 5; median R 1.000; conditional score = 1 in 4.4%; smooth curve at the 10th / 50th / 90th percentile of Z: 0.934 / 0.995 / 0.960 (`table_14_summary.csv`).
- h x 2: mean neighbours 149.1, mean other universities 52.5; < 10 neighbours 0, < 5 other universities 0; median R 1.000; conditional score = 1 in 2.2%; smooth curve at the 10th / 50th / 90th percentile of Z: 0.996 / 1.000 / 0.988 (`table_14_summary.csv`).
- Observations with fewer than 5 other universities in the window at the main h: Bergamo 2021, Bergamo 2022, Napoli L'Orientale 2021, Napoli L'Orientale 2022, Perugia Stranieri 2023 (`table_14_conditional_efficiency.csv`).
- Separability (test.sep.cont.fast, 1000 splits; own bandwidth): not rejected at 10%, not rejected at 5%, not rejected at 1% (`table_14_summary.csv`).

**Figure.** `output/figures/fig_14_conditional_ratio.pdf` - *Figure X. Ratio of conditional to unconditional Farrell scores against the lagged teaching load (simplified, descriptive): loess curves for three bandwidths and a university-bootstrap band for the main one. Curves and band are drawn only where the window contains at least 5 universities; at the extremes R falls partly mechanically (few universities in the windows). Not a causal effect.*
**Table.** `output/tables/table_14_summary.csv` - *Table X. Conditional efficiency by bandwidth: half-width, neighbours, flagged observations, median ratio and separability test.*

## 6.3 Limitations

**Sentences to adapt.** The results are descriptive associations and have several limits that the reader should keep in mind. Each limit below is stated with the evidence that motivates it.

1. **Little within-university variation.** Net of university and year effects only 2.6% of the sum of squares of the load remains (SD 0.037 against 0.229) (`table_08_ratio_sd.csv`); the observed analogue of the intervention occurs in 4 of 120 changes (`table_09_fixed_faculty.csv`). The within estimate (0.011, SE 0.350) is uninformative (`table_10_ols_long.csv`).
2. **Mediator or confounder.** Costs of financial year t-1 largely precede enrolment for academic year t-1/t, so they mostly reflect prior resources; only a small residual part could respond to the new students (`table_07_data_notes.csv`). PhD students may lie on the path from students to research or reflect prior capacity. Adding PhD students moves the load coefficient to -0.077 (SE 0.333) (`table_10_ols_long.csv`); the DAG does not claim a sufficient adjustment set (`table_16_dag_notes.csv`).
3. **Non-independent panel.** The frontier pools 183 observations of 61 universities, each three times; tests and subsampling treat them as independent (`table_12_notes.csv`).
4. **Scopus coverage and humanities universities.** Their median Farrell scores are 21.38, 13.07, 4.76 (`table_12_efficiency.csv`); without them convexity is rejected and the rule selects FDH with 37% of units efficient and a rank correlation of 0.830 (`table_13_robustness_summary.csv`). Coverage of Italian-language monographs is to be verified (data request).
5. **ADJUNCT FACULTY 2023.** 61 of 61 values are 0 in 2023 and none in 2020-2022; treated as missing and not used (`table_adjunct_check.csv`).
6. **Reference dates checked on two universities.** The dates of students, faculty and costs come from the ANVUR university indicator sheets and were checked against the workbook for Tuscia and Iuav only; they are assumed to hold for all universities (`table_07_data_notes.csv`).
7. **Research staff partly an outcome of research.** Fellows and PhD students are often funded by research projects; the rank correlation between the research-staff frontier and the faculty-only frontier is 0.838 (`table_13_robustness_summary.csv`).
8. **Unstable intervals.** 51 of 183 intervals use a subsample size m < 10 (`table_12_efficiency_summary.csv`).
9. **Boundary effect in the conditional analysis.** At the main bandwidth 5 observations have fewer than 5 other universities in their window, all at the extremes of the load (ranks 1, 180, 181, 182, 183 of 183 in Z) (`table_14_summary.csv`, `table_14_conditional_efficiency.csv`); the fall of R there is partly mechanical, and the analysis is simplified (uniform window, global bandwidth, no inference on R).
10. **NHN not identified.** With the load in the frontier, 23 of 32 starting values end at the boundary and the profile likelihood rises monotonically towards sigma_v -> 0 (`table_11_nhn_starts.csv`, `table_11_nhn_profile.csv`); its frontier coefficients are not reported. The NHN_Z elasticities use faculty only and are an indication from a different specification, not a confirmation of the returns-to-scale test of the DEA frontier (`table_11_nhn_z_returns_to_scale.csv`).

