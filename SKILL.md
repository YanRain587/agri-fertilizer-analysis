---
name: agri-fertilizer-analysis
description: "Analyze rice or oilseed-rape new-fertilizer trials, including orchard intercropping contexts, through data intake, preprocessing, EDA, visualization, mixed models, response curves, nutrient-use efficiency, and evidence-graded conclusions. Use for field or laboratory fertilizer trial datasets; do not use when no fertilizer, soil nutrient, or agronomic response question is present."
metadata:
  short-description: "稻油新型肥料试验的完整数据分析"
---

# Rice/Rapeseed Fertilizer Trial Analysis

Use this skill to turn raw rice or oilseed-rape fertilizer-trial data into an auditable analysis and a defensible conclusion. The workflow applies to conventional field trials and orchard/intercropping experiments such as the rice-rapeseed rotation rows used at Yipingu's citrus base.

Do not invent treatment meanings, experimental design, units, crop context, or conclusions. If essential metadata are missing, proceed only as far as the evidence allows and record the missing fields as limitations.

## Read the right reference

Read these as needed; do not load all of them for a simple request.

- Always start with [references/workflow.md](references/workflow.md) for the end-to-end sequence and gates.
- Read [references/data-schema.md](references/data-schema.md) before mapping or cleaning columns.
- Read [references/analysis-models.md](references/analysis-models.md) before selecting a statistical model.
- Read [references/visualization.md](references/visualization.md) before creating figures.
- Read [references/conclusion-rules.md](references/conclusion-rules.md) before stating findings or recommendations.
- Read [references/project-context.md](references/project-context.md) when the trial concerns the Yishizhuang/Yipingu cooperative base or an orchard-intercropping system.
- Consult [references/official-source-index.md](references/official-source-index.md) for the cloned official repositories and the exact files on which this skill is based.

## Non-negotiable analysis rules

1. Treat raw data as immutable. Write cleaned and derived data to new files and preserve a cleaning log.
2. Use the experimental unit as the unit of inference. Plants, soil cores, sensor readings, leaves, or technical lab replicates within a plot are subsamples unless the protocol says otherwise.
3. Map the model to the randomization. RCBD, factorial, split-plot, repeated-measures, and multi-environment trials require different random-effect structures.
4. Never guess a mixed-model formula. State the design, then supply an explicit formula. Use `agriTutorial` examples as templates for split-plot and repeated-measures analyses.
5. Define a primary response set before significance testing. Distinguish prespecified primary endpoints from exploratory responses.
6. Report effect sizes and uncertainty. A treatment conclusion needs adjusted differences or ratios, 95% confidence intervals, and practical magnitude; a p-value alone is insufficient.
7. Do not call a non-significant difference "no effect" or "equivalent." Without equivalence testing, say there is no clear evidence of a difference.
8. Do not interpret lower-order main effects across a significant interaction unless the prespecified question supports averaging over that interaction.
9. Flag outliers and failed QC checks. Never delete them silently. Run sensitivity analysis when an influential point changes the conclusion.
10. Use model diagnostics before interpreting estimates. For `lmerMod`, `glmerMod`, and `glmmTMB`, use the DHARMa workflow documented in the cloned repository.
11. Use `soiltestcorr` only for soil-test-value versus relative-yield calibration. Use `nlraa` self-starting plateau models for fertilizer-rate/dose-response curves.
12. Use `SpATS` only when plot coordinates and the randomized design permit spatial-trend estimation. Do not use spatial correction to repair a fundamentally confounded treatment layout.
13. Use `piecewiseSEM` only for a temporally or experimentally defensible causal path. Cross-sectional correlations alone do not establish pathways.
14. Do not claim reduced environmental risk unless emissions, leaching, runoff, volatilization, or other relevant losses were measured. A nitrogen-balance or dosage proxy must be labeled as a proxy.
15. Base economic conclusions on user-supplied or verifiable input/output prices and labor assumptions. Otherwise report agronomic results without an economic optimum.

## Default workflow

### 1. Check the environment and inventory the data

- Check R and package availability with `scripts/check_environment.R`.
- Run `scripts/audit_trial_data.R` on each input table before editing it.
- Identify the crop, trial location and years, treatment list, replications, blocks/rows/columns, harvest area, moisture basis, units, and measured responses.
- For the Yipingu base, distinguish orchard-intercropped upland rice from flooded paddy rice. Record distance to trees, canopy/stage, irrigation, and tree-row position when available.

### 2. Map and prepare the data

- Use `scripts/prepare_trial_data.R` with an explicit mapping file when source names differ from the canonical schema.
- Normalize names and types without changing meanings.
- Convert units only through an explicit scale and offset recorded in the mapping.
- Preserve `yield_moisture` and `yield_isfresh`. Do not silently adjust yield to another moisture basis.
- Derive N uptake, oil yield, nutrient-use-efficiency metrics, and cost variables only when all inputs and preconditions are present.

### 3. Explore and visualize

- Run `scripts/explore_trial_data.R` for descriptive summaries and publication-ready plots.
- Check missingness, treatment balance, replication, distributions, outliers, block patterns, and obvious plot-coordinate trends.
- Plot raw observations with treatment summaries and confidence intervals. Avoid bar-only charts.
- Inspect treatment-by-year and treatment-by-site patterns before pooling.

### 4. Model treatment effects

- Write an explicit formula supported by the design and run `scripts/model_treatment_effects.R`.
- Use `lmerTest::lmer()` with Kenward-Roger inference as in the cloned `agriTutorial` examples; use `emmeans` for adjusted means and planned contrasts.
- Use a count/proportion family only when dictated by the response: for example, `glmer`/`glmmTMB` with `binomial`, `poisson`, or `nbinom2`.
- Fit and report models from the prespecified plan. Use sensitivity models to test influential assumptions rather than searching for a preferred p-value.
- Save model summary, marginal means, contrasts, diagnostics, and `sessionInfo()`.

### 5. Quantify nutrient efficiency and dose response

- Calculate only estimable indices, naming the baseline and method:
  - `PFP-N = yield / N applied`.
  - `AE-N = (yield_fertilized - yield_zero-N) / N applied`.
  - `RE-N = (N uptake_fertilized - N uptake_zero-N) / N applied`, expressed as a percentage.
  - `PE-N = (yield_fertilized - yield_zero-N) / (N uptake_fertilized - N uptake_zero-N)`.
- A zero-nutrient omission plot must be comparable in block, season, crop, and management. If absent, state which indices cannot be estimated.
- For multiple fertilizer rates, run `scripts/fit_fertilizer_response.R`. Compare linear-plateau and quadratic-plateau models with AIC/AICc/BIC, convergence, residuals, and biological plausibility; do not select by R² alone.
- Report plateau/optimum estimates with confidence or bootstrap intervals and do not extrapolate far beyond the tested rate range.
- For soil-test calibration, run `scripts/fit_soil_test_calibration.R` and report bootstrap confidence intervals as recommended by the `soiltestcorr` tutorials.

### 6. Draw evidence-graded conclusions

Use [references/conclusion-rules.md](references/conclusion-rules.md). Every conclusion must identify:

- the compared treatments and nutrient rates;
- the crop, site/season scope, and analysis population;
- the adjusted effect and uncertainty;
- whether the result is primary, sensitivity, or exploratory;
- the applicable boundary and remaining uncertainty.

Classify each claim:

- **A — supported**: prespecified primary model, acceptable diagnostics, consistent magnitude, and robust sensitivity analysis.
- **B — suggestive**: directionally consistent but limited by replication, interaction, missingness, or one-year/one-site scope.
- **C — insufficient**: model not estimable, diagnostics unacceptable, confounding unresolved, or required measurements absent.

## Bundled scripts

Resolve script paths relative to this skill directory.

- `scripts/check_environment.R`: check R and required packages.
- `scripts/install_dependencies.R`: install the core or extended CRAN package set, with a dry-run option.
- `scripts/fetch_official_docs.ps1`: fetch the cited official GitHub repositories into local snapshots.
- `scripts/audit_trial_data.R`: non-destructive intake audit and profile.
- `scripts/prepare_trial_data.R`: explicit column mapping, type normalization, checks, and cleaning log.
- `scripts/explore_trial_data.R`: descriptive tables and diagnostic plots.
- `scripts/model_treatment_effects.R`: explicit mixed model, adjusted means, contrasts, and diagnostics.
- `scripts/fit_fertilizer_response.R`: linear/quadratic plateau models using `nlraa` examples.
- `scripts/fit_soil_test_calibration.R`: soil-test calibration using `soiltestcorr` examples.

## Required final output

Unless the user requests a different format, return:

1. data scope and design basis;
2. preprocessing and QC findings;
3. EDA figures and key data-quality risks;
4. model equations/structures and diagnostics;
5. adjusted treatment effects and nutrient-efficiency results;
6. dose-response or calibration result when applicable;
7. evidence-graded conclusions, recommendation, and applicability limits;
8. paths to reproducible outputs and source files.

If the data cannot support a requested conclusion, say so directly and explain which measurement or design feature is missing.
