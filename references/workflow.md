# End-to-End Workflow

Resolve script paths from the skill directory. Example commands below assume an analysis project with `data/raw/trial.csv` and `outputs/`.

## 0. Environment check

```bash
Rscript <skill>/scripts/check_environment.R
```

Record R version and package availability. The intake and audit scripts need only base R. Modeling and plotting scripts declare their package requirements and stop with a clear message if packages are missing.

Install the core set when needed:

```bash
Rscript <skill>/scripts/install_dependencies.R
```

Use `--extended` for SpATS, metan, soiltestcorr, nlraa, piecewiseSEM, metafor, and targets. Use `--dry-run` to print the install command without changing the R library.

To inspect the exact official documentation and examples on this computer:

```powershell
& <skill>/scripts/fetch_official_docs.ps1
```

The script saves GitHub `HEAD` snapshots under `<skill>/official-docs/`. These snapshots are optional development references and are not required to run the analysis scripts.

## 1. Intake audit

```bash
Rscript <skill>/scripts/audit_trial_data.R \
  --input data/raw/trial.csv \
  --output-dir outputs/00_audit
```

The audit creates:

- `audit_report.md`
- `columns.csv`
- `missingness.csv`
- `numeric_summary.csv`
- `potential_column_map.csv`

Gate 1:

- plot and treatment identifiers are identifiable;
- the crop is known;
- response units and yield moisture basis are documented;
- the number of replicates and design are known;
- no unresolved duplicate records affect inference.

If a gate fails, continue only with the analysis supported by the available metadata and list the missing fields.

## 2. Preparation

Create a mapping CSV with this header:

```csv
source,target,scale,offset,unit,required
block,block,1,0,label,true
treatment,fertilizer_type,1,0,label,true
grain_yield,yield,1,0,kg/ha,true
n_rate,N_fertilizer,1,0,kg N/ha,true
```

Run:

```bash
Rscript <skill>/scripts/prepare_trial_data.R \
  --input data/raw/trial.csv \
  --mapping data/mappings/trial_map.csv \
  --output-dir data/processed
```

Outputs:

- `analysis_ready.csv`
- `data_dictionary.csv`
- `cleaning_log.md`
- `column_mapping_applied.csv`

Rules:

- `scale` and `offset` are applied only when explicit.
- Convert kg/mu to kg/ha with `scale = 15`; convert t/ha to kg/ha with `scale = 1000`.
- Do not infer fertilizer nutrient content from a product name. Use measured or lab-reported nutrient rates.
- Do not standardize yield moisture unless the project protocol defines a target moisture.
- Keep missing values as `NA`; do not use zero to encode missing.

Gate 2:

- required identifiers and primary response exist;
- treatment labels and rates are interpretable;
- unit conversions are documented;
- row count is conserved unless duplicates were explicitly resolved and logged.

## 3. Exploratory analysis

```bash
Rscript <skill>/scripts/explore_trial_data.R \
  --input data/processed/analysis_ready.csv \
  --response yield \
  --treatment treatment \
  --block block \
  --output-dir outputs/10_eda
```

Outputs:

- `descriptive_summary.csv`
- `treatment_effects_raw.png`
- `response_distribution.png`
- `block_treatment_profile.png`

Inspect:

- missingness by treatment, block, year, and crop;
- replication and treatment balance;
- distribution and variance differences;
- treatment means with confidence intervals and raw points;
- block/year interaction or positional gradients;
- impossible values, unit errors, or zero values that may be missing data.

## 4. Model treatment effects

Specify the formula after inspecting the design. Do not rely on a default.

Example for a randomized complete block design:

```bash
Rscript <skill>/scripts/model_treatment_effects.R \
  --input data/processed/analysis_ready.csv \
  --formula "yield ~ treatment + (1 | block)" \
  --emmeans "~ treatment" \
  --output-dir outputs/20_models/yield
```

Example adapted from the official `agriTutorial` rice split-split-plot example:

```bash
Rscript <skill>/scripts/model_treatment_effects.R \
  --input data/processed/analysis_ready.csv \
  --formula "yield ~ block + nitrogen * management + variety + (1|block:main_plot) + (1|block:main_plot:sub_plot)" \
  --emmeans "~ nitrogen|variety" \
  --output-dir outputs/20_models/yield_split_plot
```

The formula must use actual columns and the true randomization strata.

Outputs:

- `model_summary.txt`
- `anova.csv`
- `emmeans.csv`
- `contrasts.csv`
- `diagnostics.png`
- `sessionInfo.txt`

Gate 4:

- model converged;
- contrasts are estimable;
- residuals show no material, unexplained pattern;
- influential observations are investigated;
- sensitivity analysis does not overturn conclusions that will be labeled grade A.

## 5. Nutrient efficiency

Construct a results table that explicitly records:

- zero-nutrient control source;
- treatment N rate;
- fertilizer source and timing;
- yield and moisture basis;
- measured aboveground N uptake source;
- formula and stock/flow units.

Only calculate indices whose baseline and measurements exist. If a baseline is absent, omit the index rather than borrowing an unmatched mean.

## 6. Dose response

For fertilizer rate response:

```bash
Rscript <skill>/scripts/fit_fertilizer_response.R \
  --input data/processed/analysis_ready.csv \
  --x N_fertilizer \
  --y yield \
  --output-dir outputs/30_response/yield
```

For soil-test calibration:

```bash
Rscript <skill>/scripts/fit_soil_test_calibration.R \
  --input data/processed/soil_test_yield.csv \
  --stv soil_available_P \
  --ry relative_yield \
  --method quadratic \
  --bootstrap 1000 \
  --output-dir outputs/30_response/soil_P
```

Do not use the soil-test calibration script with fertilizer rate on the x-axis. Use `fit_fertilizer_response.R` for that purpose.

## 7. Spatial and multi-environment analyses

Use `SpATS` only when:

- plot row/column or coordinates are available;
- the response has enough plots for a spatial trend;
- treatment is not confounded with field position.

Use `metan` only when the dataset contains a repeated treatment/product × environment × replicate structure and the requested analysis is AMMI, GGE, BLUP, or stability.

For Yipingu orchard rows, include distance to tree row, tree age/stage, canopy or shade, irrigation, and row/column position as design variables or diagnostics when available.

## 8. Mechanism and synthesis

- Use `piecewiseSEM` for a prespecified path such as soil supply → nutrient uptake → biomass → yield/quality.
- Use models matched to each response class and account for shared plots/random effects.
- Treat indirect effects as mechanistic evidence only when temporal order and experimental intervention support them.
- Use `metafor` for synthesis of trials only after applying the same treatment and outcome definitions across studies.

## 9. Reproduction and reporting

- Put functions in `R/`, raw data in `data/raw/`, derived data in `data/processed/`, scripts in `scripts/`, and deliverables in `outputs/`.
- Record seeds for bootstrap or simulation.
- Use `targets` to define dependencies and rerun only outdated steps.
- Use Quarto or an equivalent reproducible report to render tables and figures from saved outputs.
- Save `sessionInfo()`, package versions, formulas, contrasts, and random seed.

## Minimum final conclusion package

The conclusion must separate:

1. data-supported primary effects;
2. robustness and sensitivity;
3. exploratory mechanism;
4. economic or environmental evaluation if measured;
5. applicability limits;
6. additional data needed for grade-A generalization.
