# Canonical Data Schema

The field names below follow recurring variables in the cloned Carob agricultural-trial scripts. Additional orchard-specific fields are marked as study-specific covariates.

## Identifiers and experimental design

| Canonical field | Meaning |
|---|---|
| `trial_id` | Unique trial identifier |
| `plot_id` | Unique experimental plot identifier |
| `block` | Statistical block or replicate stratum |
| `rep` | Replicate number when distinct from block |
| `main_plot` | Main-plot unit in a split-plot design |
| `sub_plot` | Sub-plot unit in a split-plot design |
| `row` | Field row coordinate or row identifier |
| `col` | Field column coordinate or column identifier |
| `location` | Site name |
| `latitude`, `longitude` | Geographic coordinates |
| `year`, `season` | Study year and crop season |
| `crop` | `rice`, `upland rice`, `rapeseed`, or `oilseed rape` as appropriate |
| `variety` | Cultivar name |
| `planting_date`, `harvest_date` | Management dates |

## Treatment and fertilizer variables

| Canonical field | Meaning |
|---|---|
| `treatment` | Full treatment label |
| `fertilizer_type` | Conventional fertilizer, controlled-release fertilizer, bio-organic fertilizer, etc. |
| `product_name` | Commercial or experimental product name |
| `N_fertilizer`, `P_fertilizer`, `K_fertilizer` | Applied nutrient rates in kg nutrient/ha |
| `application_date` | Date(s) of application |
| `application_method` | Basal, split, fertigation, banded, broadcast, etc. |
| `application_count` | Number of applications |

Product names do not identify nutrient rates. Use measured or documented nutrient contents.

## Yield, quality, and plant measurements

| Canonical field | Meaning |
|---|---|
| `yield` | Marketable grain/seed yield on a documented basis |
| `yield_part` | Grain, seed, oil, biomass, etc. |
| `yield_moisture` | Moisture percentage attached to yield |
| `yield_isfresh` | Whether the reported yield is fresh or dry basis |
| `aboveground_biomass` | Biomass on a documented moisture basis |
| `harvest_index` | Harvest index |
| `N_content`, `P_content`, `K_content` | Tissue nutrient concentration in a documented fraction |
| `N_uptake`, `P_uptake`, `K_uptake` | Aboveground nutrient uptake in kg/ha |
| `oil_content`, `protein_content` | Quality concentration with basis |
| `lai`, `spad`, `plant_height` | Growth or physiological measurements |

## Soil and environment

| Canonical field | Meaning |
|---|---|
| `soil_pH` | Soil pH with method/solution noted |
| `soil_organic_carbon` | Soil organic carbon on a documented basis |
| `soil_texture` | Texture class |
| `soil_mineral_N` | Soil mineral N, depth, and sampling date |
| `soil_available_P`, `soil_available_K` | Extractable nutrients with method |
| `soil_moisture` | Moisture and depth |
| `air_temperature`, `rainfall` | Weather covariates |

## Orchard-intercropping covariates

Use only when recorded:

- `tree_age`
- `tree_distance`
- `canopy_cover`
- `shade_fraction`
- `irrigation_position`
- `tree_row_position`
- `citrus_yield`, `citrus_quality` for co-benefit or risk assessment

Do not impute these without a documented method.

## Common Chinese-name candidates

The audit script recognizes obvious candidates, but the final mapping must be checked manually:

- 试验编号 → `trial_id`
- 小区号/小区编号 → `plot_id`
- 区组/重复 → `block` or `rep`
- 处理/施肥处理 → `treatment`
- 肥料类型/产品 → `fertilizer_type`
- 施氮量 → `N_fertilizer`
- 产量/籽粒产量/油菜籽产量 → `yield`
- 年份 → `year`
- 季别/季次 → `season`
- 品种 → `variety`
- 作物 → `crop`

An automatic candidate is not a verified mapping.

## Mapping-file contract

Use a CSV with:

```text
source,target,scale,offset,unit,required
```

- `source`: exact input column name.
- `target`: canonical output column name.
- `scale`: multiplicative factor; use `1` if none.
- `offset`: additive factor; use `0` if none.
- `unit`: resulting unit or label.
- `required`: `true` or `false`.

Conversion occurs as:

```text
target = source * scale + offset
```

## Derived variables

Create derived variables only when preconditions hold:

- `oil_yield = seed_yield * oil_content / 100`, with both on compatible bases.
- Aboveground nutrient uptake = sum of component dry mass × concentration.
- `PFP-N = yield / N_fertilizer`.
- `AE-N = (yield_fertilized - yield_zero_N) / N_fertilizer`.
- `RE-N (%) = 100 * (N_uptake_fertilized - N_uptake_zero_N) / N_fertilizer`.
- `PE-N = (yield_fertilized - yield_zero_N) / (N_uptake_fertilized - N_uptake_zero_N)`.
- Nitrogen surplus proxy = nutrient inputs - aboveground nutrient removal; label it as a balance proxy, not a loss measurement.

Do not divide by zero. Do not reuse a zero treatment from another year, site, or experimental stratum without a stated justification.
