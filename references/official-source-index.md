# Official Source Index

Snapshot date: 2026-12-14.

The portable snapshot root is:

`official-docs/` beside the Skill directory.

These are source snapshots downloaded from the public GitHub archives; the local marker `.source-repo` records the source repository. Official GitHub URLs are listed for update and provenance checks.

Fetch or update the snapshots on a new computer with:

```powershell
& "$HOME\.agents\skills\agri-fertilizer-analysis\scripts\fetch_official_docs.ps1"
```

The snapshots are intentionally excluded from the repository so third-party repositories retain their own source distribution and licenses.

| Local directory | GitHub repository | Version/status | Key official files used |
|---|---|---|---|
| `cran__agriTutorial` | <https://github.com/cran/agriTutorial> | 0.1.5 | `man/example1.Rd`, `example3.Rd`, `example4.Rd`, `example5.Rd` |
| `adriancorrendo__soiltestcorr` | <https://github.com/adriancorrendo/soiltestcorr> | 2.2.1 | `vignettes/linear_plateau_tutorial.Rmd`, `quadratic_plateau_tutorial.Rmd`, `bootstrapping_tutorial.Rmd` |
| `femiguez__nlraa` | <https://github.com/femiguez/nlraa> | 1.9.11 | `man/SSlinp.Rd`, `man/SSquadp3.Rd`, `vignettes/Bootstrapping.Rmd` |
| `lme4__lme4` | <https://github.com/lme4/lme4> | 2.1-1 | `vignettes/lmer.Rnw`, `glmer.Rnw`, `covariance_structures.Rmd` |
| `rvlenth__emmeans` | <https://github.com/rvlenth/emmeans> | 2.0.6 | `vignettes/comparisons.Rmd`, `models.Rmd`, `confidence-intervals.Rmd` |
| `florianhartig__DHARMa` | <https://github.com/florianhartig/DHARMa> | 0.5.2 | root `README.md`, `DHARMa/vignettes/DHARMa.Rmd` |
| `cran__SpATS` | <https://github.com/cran/SpATS> | 1.0-20 | `man/SpATS.Rd`, `man/obtain.spatialtrend.Rd` |
| `NEPEM-UFSC__metan` | <https://github.com/NEPEM-UFSC/metan> | 1.20.0 | `README.md`, `vignettes/metan_start.Rmd`, `vignettes/vignettes_blup.Rmd` |
| `jslefche__piecewiseSEM` | <https://github.com/jslefche/piecewiseSEM> | 2.3.3 | `README.md` |
| `wviechtb__metafor` | <https://github.com/wviechtb/metafor> | 5.3-6 | `README.md`, package manual and vignettes |
| `ropensci__targets` | <https://github.com/ropensci/targets> | 1.12.1.9000 | `README.md`, `vignettes/` |
| `carob-data__carob` | <https://github.com/carob-data/carob> | snapshot | `README.md`, `scripts/agronomy/`, standardized field names |
| `carob-data__carobiner` | <https://github.com/carob-data/carobiner> | 0.7-31 | `README.md`, `R/`, `man/` |

## Source-to-skill decisions

- `agriTutorial` supplies the design-aware split-plot, repeated-measure, polynomial-rate, and model-diagnostic patterns.
- `soiltestcorr` supplies soil-test-value/relative-yield calibration and bootstrap guidance.
- `nlraa` supplies self-starting linear- and quadratic-plateau functions for rate-response curves.
- `lme4`, `emmeans`, and `DHARMa` supply mixed-model, adjusted-contrast, and residual-diagnostic code.
- `SpATS` supplies spatial field-trend correction.
- `metan` supplies multi-environment AMMI/GGE/BLUPs.
- `piecewiseSEM` supplies explicitly specified path models.
- `metafor` supports cross-study synthesis.
- `targets` supplies reproducible pipeline structure.
- Carob supplies canonical agricultural-data naming and ETL principles.

Do not treat software source code as evidence of an agronomic cause. Statistical conclusions still require the trial design, measured data, and biological interpretation.
