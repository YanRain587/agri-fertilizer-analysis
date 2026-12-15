# Modeling Recipes From Official Examples

Use a model only when its assumptions and randomization structure match the trial. The snippets below are adapted from the cloned repositories named in each subsection.

## Design-to-model mapping

| Design | Fixed-effect focus | Random-effect focus |
|---|---|---|
| RCBD | Treatment and prespecified contrasts | Block |
| Factorial RCBD | Factors, interaction, planned slices | Block |
| Split-plot | Main-plot and sub-plot treatment effects | Main-plot error, sub-plot residual |
| Split-split-plot | Three treatment strata | Each randomization stratum |
| Repeated measurements | Time, treatment, treatment×time | Plot and serial correlation |
| Multiple years/sites | Treatment, environment, treatment×environment | Environment and design strata as justified |
| Count response | Treatment on link scale | Design and repeated-measures strata |
| Proportion/count proportion | Binomial response | Design and overdispersion structure |

## 1. Rice split-split-plot example

Official source: `agriTutorial`, `man/example1.Rd`.

The official example uses:

```r
require(lmerTest)
require(emmeans)
require(pbkrtest)

rice.means <- lmer(
  yield ~ Replicate + management + nitrogen * variety +
    (1 | Replicate:Main) + (1 | Replicate:Main:Sub),
  data = rice
)

anova(rice.means, ddf = "Kenward-Roger", type = 1)
emmeans::emmeans(rice.means, ~ nitrogen)
emmeans::emmeans(rice.means, ~ nitrogen * variety)
```

Use actual column names and randomization strata. Do not copy `Main` or `Sub` literally.

## 2. Quantitative nitrogen-rate analysis

Official source: `agriTutorial`, `man/example1.Rd`.

The source rescales nitrogen by 100 before constructing raw polynomials:

```r
N <- poly(rice$nrate / 100, 4, raw = TRUE)
colnames(N) <- c("Linear_N", "Quadratic_N", "Cubic_N", "Quartic_N")
rice <- cbind(rice, N)

rice.quadN <- lmer(
  yield ~ Replicate + management + variety * Linear_N + Quadratic_N +
    (1 | Replicate:Main) + (1 | Replicate:Main:Sub),
  data = rice
)
summary(rice.quadN, ddf = "Kenward-Roger")
```

Treat polynomial significance as evidence about response shape, not an automatic optimal-rate estimate.

## 3. Repeated measurements

Official source: `agriTutorial`, `man/example4.Rd`.

The official example compares independent, compound-symmetry, exponential, and unstructured covariance models with AIC and variograms:

```r
corExp_nugget <- gls(
  y ~ factweek * (Replicate + variety),
  corr = corExp(form = ~ varweek | factplot, nugget = TRUE),
  data = sorghum
)
anova(corExp_nugget)
variogram(corExp_nugget)
```

Prefer the simpler covariance model when fit is comparable. Do not select an unstructured covariance model only by log-likelihood while ignoring parameter count.

## 4. Adjusted means and contrasts

Official source: `emmeans` vignettes and `agriTutorial`, `man/example1.Rd`.

```r
mm <- emmeans::emmeans(model, ~ treatment)
contrast(mm, method = "pairwise")
```

Use prespecified contrasts relevant to the fertilizer product:

- new fertilizer versus conventional fertilizer at equal nutrient input;
- reduced-rate new fertilizer versus full-rate conventional practice;
- each treatment versus the common control;
- dose trend or selected rate contrasts.

When an interaction is significant, compare treatment slices within the interacting factor rather than reporting misleading averaged main effects.

## 5. Diagnostics

Official source: `DHARMa`, `README.md` and `DHARMa/vignettes/DHARMa.Rmd`.

```r
simulationOutput <- DHARMa::simulateResiduals(fittedModel = model, plot = TRUE)
DHARMa::testDispersion(simulationOutput)
DHARMa::testUniformity(simulationOutput)
DHARMa::testOutliers(simulationOutput)
```

DHARMa's vignette recommends judging the magnitude of a residual problem, not its p-value alone. Large-sample tests can flag very small deviations. A residual pattern indicates model misspecification but does not automatically invalidate every estimate; assess whether the misspecification affects the target contrast.

## 6. Spatial field trend

Official source: `SpATS`, `man/SpATS.Rd`.

```r
wheatdata$R <- as.factor(wheatdata$row)
wheatdata$C <- as.factor(wheatdata$col)

m0 <- SpATS(
  response = "yield",
  spatial = ~ SAP(col, row, nseg = c(10, 20), degree = 3, pord = 2),
  genotype = "geno",
  fixed = ~ colcode + rowcode,
  random = ~ R + C,
  data = wheatdata,
  control = list(tolerance = 1e-03)
)
summary(m0, which = "all")
plot(m0)
plot(variogram(m0))
```

`genotype` must be a factor. If a treatment/product label occupies that role, document the substitution. The spatial term is not a substitute for randomization.

## 7. Fertilizer-rate response curves

Official source: `nlraa`, `man/SSlinp.Rd`, `man/SSquadp3.Rd`, and `vignettes/Bootstrapping.Rmd`.

```r
fit.lp <- nls(yield ~ SSlinp(NF, a, b, xs), data = barley)
fit.qp <- nls(yield ~ SSquadp3(NF, a, b, c), data = barley)
```

`SSlinp` parameters are intercept `a`, slope `b`, and break-point `xs`. `SSquadp3` directly models a quadratic phase followed by a plateau; the break-point is `-0.5*b/c`, and the asymptote is `a - b^2/(4c)`.

Compare candidate models with AIC/AICc/BIC, convergence, residuals, and biological plausibility. Report a breakpoint only if enough rates bracket it and the curve is stable. The official bootstrapping vignette demonstrates `boot_nls()` when profile or Wald intervals are unreliable.

## 8. Soil-test calibration

Official source: `soiltestcorr`, `vignettes/linear_plateau_tutorial.Rmd` and `vignettes/quadratic_plateau_tutorial.Rmd`.

```r
library(soiltestcorr)
corr_df <- soiltestcorr::data_test

quadratic_plateau(corr_df, STV, RY, tidy = TRUE)
linear_plateau(corr_df, STV, RY, tidy = TRUE)

boot_qp <- boot_quadratic_plateau(corr_df, STV, RY, n = 500)
quantile(boot_qp$CSTV, probs = c(0.025, 0.5, 0.975))
```

These functions estimate a critical soil test value from soil test value (`STV`) and relative yield (`RY`). The official tutorials warn that default Wald intervals for the critical value are generally unreliable and recommend bootstrapping.

## 9. Multiple environment trials

Official source: `metan`, `vignettes/metan_start.Rmd` and `vignettes/vignettes_blup.Rmd`.

Use this only with an explicit product/treatment × environment × replicate structure:

```r
library(metan)
inspect(data_ge)

ammi_model <- performs_ammi(data_ge, ENV, GEN, REP, resp = c(GY, HM))
model2 <- gamem_met(data_ge, ENV, GEN, REP, everything())
```

AMMI/GGE/BLUP outputs are exploratory unless prespecified. Confirm the meaning of `GEN`, `ENV`, and responses before renaming a fertilizer product as `GEN`.

## 10. Mechanism

Official source: `piecewiseSEM`, `README.md`.

```r
modelList <- psem(
  lm(response_1 ~ treatment + covariate, data),
  glm(response_2 ~ response_1 + treatment, "poisson", data),
  lm(yield ~ response_2 + treatment, data),
  data
)
summary(modelList)
```

Use response classes and random structures that match the data. Prespecify direction from temporal order or treatment effects. Check d-separation and correlated errors; do not modify paths solely to obtain significance.

## 11. Model-selection caution

- AIC/AICc/BIC compares candidate models fitted to comparable observations.
- R² alone does not establish causal or predictive validity.
- Cross-validation or bootstrap is preferable when estimating predictive accuracy or an optimum.
- Sensitivity analysis should include influential plots, alternative defensible structures, and missing-data handling.
