# Data dictionary

Seven CSVs. `analysis_ready.csv` is the plot-level trial record and the primary
input; the rest are derived tables written out by the R analysis so the figure
scripts do not have to refit the models.

Missing values are empty fields.

---

## `analysis_ready.csv` — 112 rows, one per plot

**Identifiers and treatments**

| Column | Meaning |
|---|---|
| `Year_AD` | calendar year, 2019 to 2022 |
| `Year_ROC` | same year on the Republic of China calendar (108 to 111) |
| `Season` | `First` or `Second` cropping season |
| `Env` | environment key, `<Year_AD>_<Season>`; 8 levels |
| `Water` | irrigation regime, `CP` (continuous ponding) or `AWD` |
| `Replicate` | `rep1` or `rep2` within an environment |
| `Block` | main-plot key, `<Env>_<Replicate>` |
| `Fertilizer_N` | nitrogen rate, kg N ha⁻¹ (80, 120, 160, 200) |
| `Fert_N`, `Fert_F` | duplicates of `Fertilizer_N`, kept for compatibility with the R scripts |

**Lodging**

| Column | Meaning |
|---|---|
| `Lodging_Grade` | visual grade, 0 (none) to 3 (severe) |
| `Lodging_Pct` | lodged area of the plot, % |
| `Lodging_Bin` | `Lodging` if `Lodging_Grade` ≥ 1, else `NonLodging` |
| `Lodging_Risk` | `Y`/`N` recoding of `Lodging_Bin`; the response of the lodging-risk model |

**Yield and yield components** — measured on threshed samples of 100 plants per plot; components on four plants per plot

| Column | Unit |
|---|---|
| `Corrected_Yield` | grain yield at 13% moisture, kg ha⁻¹ |
| `SinglePlant_Yield_g` | single-plant grain yield, g |
| `Panicle_N` | panicles per plant |
| `Filled_Grains_Panicle`, `Total_Grains_Panicle` | grains per panicle |
| `Fertility_Rate` | filled grains as % of total grains |
| `TGW` | 1000-grain weight, g |

**Canopy** — end-of-season values; the weekly trajectories are in `growth_traj.csv`

| Column | Unit |
|---|---|
| `Final_PH` | plant height, cm |
| `Final_Tiller` | tillers per hill |
| `Final_Canopy` | canopy index from the final survey |
| `GCR`, `NDVI`, `NDRE` | vegetation indices from unmanned-aerial-vehicle imagery |

**Grain quality** — 2019 to 2021 only, so 88 of the 112 rows carry values

| Column | Unit | Instrument |
|---|---|---|
| `Chalk_Rate` | chalky grains, % | TPMZ-A appearance analyser |
| `Good_Rice_Rate` | intact grains, % | TPMZ-A |
| `Protein`, `Moisture`, `Amylose` | % | Kett AN-820 |
| `Appearance_Score`, `Hardness`, `Stickiness`, `Balance`, `Taste_TC`, `Taste_ML` | eating-quality scores | Satake RHS1A / RHS1B |

**Phenology and season weather** — constant within an environment × regime

| Column | Unit |
|---|---|
| `Growth_Days`, `Days_To_Harvest` | days from transplanting |
| `Total_GDD`, `GDD_To_Harvest`, `GDD_95pct` | accumulated growing degree days, °C d |
| `Cum_Rain_PostHeading` | rainfall from heading to maturity, mm |
| `Rain_Days_PostHeading` | days with measurable rain after heading |
| `Wind10_Events` | days with wind above the 10 m s⁻¹ threshold after heading |
| `Seas_MeanTemp_C` | season mean air temperature, °C |
| `Seas_TotalRain_mm` | season total rainfall, mm |

**Water management** — from field water-level and gate records; constant within an environment × regime

| Column | Unit |
|---|---|
| `Total_Irr_m3` | applied irrigation over the season, m³ |
| `Irr_Count` | number of irrigation events |
| `Avg_ReIrr_Cycle_Days` | mean interval between irrigations, d |
| `Standing_Water_Days`, `Standing_Water_Pct` | days (and % of season) with ponded water |
| `Soil_Exposed_Days`, `Soil_Exposed_Pct` | days (and % of season) with the soil surface exposed |
| `Mean_WL_cm`, `Max_WL_cm` | water level, cm |
| `Dry_Events` | number of drying cycles |
| `Avg_Drain_Duration_Days`, `Avg_Pond_Duration_Days` | mean length of a drying and of a ponded phase, d |
| `Water_Use_Efficiency` | field water-use-efficiency index as computed in the source analysis. It is not simply yield divided by applied irrigation, and only its AWD:CP ratio is interpreted. For yield per unit of applied irrigation use `wp_summary.csv`. |

---

## `growth_traj.csv`

Weekly plant-height and tiller surveys against accumulated growing degree days,
by environment, regime and nitrogen rate. Two header rows; the figure script
reads it with `header=1`. Input to `fig4.py` (Figure 5).

## `wp_summary.csv` — 4 rows

Season × regime means used for the water-productivity ratio.

| Column | Meaning |
|---|---|
| `Season`, `Water` | grouping |
| `Yield` | mean grain yield, kg ha⁻¹ |
| `Irr` | mean applied irrigation, m³ |
| `WP_mean` | mean water productivity, yield per unit of applied irrigation |

## `lodging_cv_performance.csv` and `loeo_cv_performance.csv` — 2 rows each

Discrimination of the two lodging classifiers. The first file is
within-environment cross-validation, the second is leave-one-environment-out.

| Column | Meaning |
|---|---|
| `Model` | `RandomForest` or `Logistic` |
| `AUC` | area under the ROC curve |
| `Brier` | Brier score |
| `Accuracy` | classification accuracy |

## `pareto_front.csv` — 38 rows

Response-surface predictions on the nitrogen grid, per season and regime.

| Column | Meaning |
|---|---|
| `Season`, `Water`, `Fert_N` | grid point |
| `Yield`, `Chalk`, `Protein` | predicted responses |
| `LodgeProb` | predicted lodging probability |
| `NetProfit` | predicted net return, NT$ ha⁻¹ |
| `Feasible` | `TRUE` when `LodgeProb` ≤ 0.50 |

## `climate_sensitivity.csv` — 88 rows

The full post-heading climate sweep, per season, regime and water-supply scenario.

| Column | Meaning |
|---|---|
| `Season`, `Water` | grouping |
| `Scenario` | water-supply scenario, `pumped` (irrigation water is paid for) or the gravity-fed canal case |
| `Stress` | post-heading stress index, 0 (mildest observed for that season) to 1 (most severe) |
| `N_feasible_max` | highest nitrogen rate still meeting the lodging constraint, kg N ha⁻¹ |
| `N_opt` | net-return-maximising rate within that constraint, kg N ha⁻¹ |
| `NetProfit_opt` | net return at `N_opt`, NT$ ha⁻¹ |

## `climate_sensitivity_v2.csv` — 22 rows

The regime-neutral summary of the sweep that the figure uses. Empty rows are
stress levels where no nitrogen rate satisfies the lodging constraint.

| Column | Meaning |
|---|---|
| `Season`, `Stress` | grouping |
| `N_feasible_opt` | feasible optimal nitrogen rate, kg N ha⁻¹ |
| `NetProfit_pumped` | net return under the pumped scenario, NT$ ha⁻¹ |
| `NetProfit_pct_of_mean` | that net return as a percentage of the season's own observed-mean baseline |
