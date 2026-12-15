# Visualization Standard

Create figures from the cleaned analysis dataset and state the aggregation unit.

## Required exploratory figures

### 1. Treatment response with raw observations

Show:

- every experimental plot as a point;
- treatment mean with 95% confidence interval;
- treatment order based on the protocol or mean response;
- sample size per treatment;
- response units and moisture basis.

Prefer points plus interval and mean symbol over bar-only charts.

### 2. Distribution check

Show treatment distributions using boxplots or violins with raw points. Use the same response scale as the primary analysis. Do not log-transform a plot label without explaining the transformation.

### 3. Block and replication profile

Plot treatment response by block and by block × treatment when enough data exist. This exposes imbalance, block outliers, and treatment-by-block anomalies similar to `agriTutorial` Example 1.

### 4. Missingness and data quality

Report missing percentage by variable, treatment, block, year, and crop. Highlight impossible values and nonnumeric text in numeric fields.

### 5. Spatial or orchard profile

If coordinates or orchard covariates exist, plot:

- response against row/column;
- response against distance to tree row;
- treatment map across the orchard field;
- canopy/shade or irrigation position if available.

The goal is to detect confounding and trend, not to imply causation.

## Model figures

### Adjusted treatment effects

Plot model-adjusted contrasts as points with 95% confidence intervals and a zero-effect reference line. Put the comparison direction in the label: “New fertilizer minus conventional fertilizer.”

### Interaction figure

When an interaction is material, plot separate treatment profiles by year, site, soil class, variety, or management stratum. Do not display only averaged main effects.

### Dose-response figure

Show:

- raw experimental units;
- each candidate curve;
- tested rate range;
- optimum/breakpoint with confidence or bootstrap interval;
- axis labels with nutrient and yield units.

Do not extrapolate the plotted curve beyond the tested range without a distinct dashed extrapolation.

### Soil-test calibration figure

Show soil test value, relative yield, fitted curve, critical value, and bootstrap interval. Label the response as relative yield and state how 100% was defined.

### Diagnostics

Save residual and fitted-value diagnostics. For hierarchical models, use DHARMa scaled residuals and include dispersion, uniformity, outlier, and relevant predictor/spatial checks.

## Style rules

- Use color-blind-safe palettes.
- Keep treatment order stable across figures.
- Include units in every axis label.
- Prefer direct labels over crowded legends.
- Show uncertainty and n.
- Do not hide failed plots or non-significant treatments.
- Export one editable/vector format and one preview format when possible.
