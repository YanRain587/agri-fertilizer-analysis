# Evidence-Graded Conclusion Rules

Conclusions must be derived from saved model outputs, not from visual impression.

## Claim grades

### Grade A — supported

Use when all apply:

- prespecified primary response and contrast;
- experimental design supports the causal contrast;
- model converged and diagnostics are acceptable;
- adjusted effect has a biologically/agronomically meaningful magnitude and sufficiently narrow interval;
- influential-point and reasonable alternative-model sensitivity checks do not reverse the decision.

### Grade B — suggestive

Use when:

- direction and magnitude are consistent;
- evidence is limited to one site/year, few blocks, a significant interaction, missingness, or lower-precision interval;
- sensitivity analysis is limited or only partially possible.

### Grade C — insufficient

Use when:

- no comparable randomized control or fertilizer baseline;
- treatment and field position are confounded;
- the model is not estimable or diagnostics show material misspecification;
- the required measurement is absent;
- the requested comparison relies on an unsupported extrapolation.

## Required wording

### Treatment contrast

State:

1. comparison direction;
2. model-adjusted absolute difference;
3. relative difference when meaningful;
4. 95% confidence interval;
5. scope: crop, site/season, rate, moisture basis.

Example structure:

> In the prespecified mixed model for the tested rice trials, the new fertilizer changed adjusted grain yield relative to the equal-nutrient conventional fertilizer by X kg/ha (95% CI L to U), corresponding to R%. The result is grade B because only one orchard-intercropped upland-rice season had complete harvest data.

Do not replace the example variables with numeric values unless those numbers come from the analysis.

### No clear difference

Use:

> The interval included effects of both negative and positive practical importance, so the trial did not establish equivalence.

Do not use:

> The fertilizer had no effect.

### Interaction

State that the treatment effect depended on the interacting factor and report the stratum-specific contrasts. Do not conclude a universal recommendation from one significant slice.

### Nutrient-use efficiency

Name the index and baseline. Example:

> Apparent nitrogen recovery efficiency, calculated against the block-matched zero-N plots, was X percentage points higher (95% CI ...).

Do not report aggregation efficiency as recovery efficiency.

### Dose response

State:

- tested rate range;
- candidate models and selection evidence;
- breakpoint/optimal rate and interval;
- convergence and sensitivity;
- whether the optimum is biological/agronomic or economic.

If the breakpoint lies at an observed boundary or lacks a stable interval, do not recommend it as an optimum.

### Economic conclusion

Report only with documented:

- fertilizer products and delivered cost;
- application/labor/machinery cost differences;
- crop or oil revenue basis;
- time horizon and interest assumptions if relevant.

Otherwise state that economic optimality was not assessed.

### Environmental conclusion

Measured emissions/losses can support a direct environmental conclusion. Otherwise:

- nitrogen surplus/balance is a proxy;
- lower application rate alone does not prove lower environmental loss;
- unmeasured CH4, N2O, NH3, runoff, or leaching must be listed as missing.

## Robustness checks

Check at least the applicable items:

- leave-one-block-out or leave-one-site-out when enough units exist;
- raw versus transformed scale;
- alternative defensible random-effects/correlation structure;
- influential points;
- complete-case versus prespecified missing-data analysis;
- ridge/plateau model comparison;
- rate-response range truncation;
- treatment-by-year/site interactions.

## Final research conclusion format

1. **Scope and design**: crop, site/season, number of plots, treatment structure.
2. **Primary effect**: adjusted contrast with CI and practical magnitude.
3. **Nutrient efficiency**: indices, baseline, and uncertainty.
4. **Dose-response**: optimum/breakpoint or why not estimable.
5. **Mechanistic result**: only if supported by the design.
6. **Economic/environmental result**: measured or explicitly not assessed.
7. **Robustness and limitations**.
8. **Recommendation**: what can be used now, under which conditions, and what next trial is needed.
9. **Claim grades**: A/B/C for each major conclusion.
