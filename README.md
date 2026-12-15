# Agri-Fertilizer Analysis Skill

A user-level Codex Agent Skill for reproducible preprocessing, exploratory analysis, visualization, statistical modeling, and evidence-graded conclusions from rice or oilseed-rape new-fertilizer trials. It also covers orchard-intercropping contexts such as the rice-rapeseed rotation rows described for Yipingu's citrus base.

## What is included

- `SKILL.md`: discovery metadata and non-negotiable analysis rules.
- `references/`: design-aware workflow, canonical data schema, statistical recipes, visualization rules, conclusion grading, project context, and official source index.
- `scripts/`: R scripts for environment checks, dependency installation, data audit, preparation, EDA, treatment models, fertilizer response curves, and soil-test calibration.
- `scripts/fetch_official_docs.ps1`: downloads the cited official GitHub repositories as local snapshots for documentation inspection.

The repository does not vendor or redistribute the full third-party package repositories. It links to them and can fetch snapshots locally.

## Install on another computer

Clone the repository into the Codex user Skill directory.

### Windows PowerShell

```powershell
git clone https://github.com/YanRain587/agri-fertilizer-analysis.git "$HOME\.agents\skills\agri-fertilizer-analysis"
```

### macOS or Linux

```bash
git clone https://github.com/YanRain587/agri-fertilizer-analysis.git "$HOME/.agents/skills/agri-fertilizer-analysis"
```

Open a new Codex session and invoke:

```text
$agri-fertilizer-analysis
```

## Install R dependencies

The audit and preparation scripts require only base R. Full modeling and visualization require additional packages.

```powershell
& 'C:\Program Files\R\R-4.6.1\bin\Rscript.exe' `
  "$HOME\.agents\skills\agri-fertilizer-analysis\scripts\install_dependencies.R" --extended
```

Adapt the Rscript path to the R installation on the current computer. For the core set only, omit `--extended`.

## Fetch official documentation snapshots

```powershell
& "$HOME\.agents\skills\agri-fertilizer-analysis\scripts\fetch_official_docs.ps1"
```

Snapshots are written to `official-docs/` beside the Skill unless `-OutputDirectory` is supplied.

## Basic workflow

1. Run `scripts/audit_trial_data.R`.
2. Map columns and run `scripts/prepare_trial_data.R`.
3. Run `scripts/explore_trial_data.R`.
4. Specify the randomization-based formula and run `scripts/model_treatment_effects.R`.
5. Fit response curves with `scripts/fit_fertilizer_response.R` or soil-test calibration with `scripts/fit_soil_test_calibration.R`.
6. Apply the evidence-grading rules before writing the conclusion.

See [references/workflow.md](references/workflow.md) for commands and gates.

For original requirements, see [USER_REQUIREMENTS.md](USER_REQUIREMENTS.md). For completed local operations, GitHub status, and cross-computer migration steps, see [HANDOFF.md](HANDOFF.md).

## Scope and limits

- Do not use an invented model structure when design metadata are missing.
- Do not convert non-significant results into equivalence claims.
- Do not claim environmental mitigation without measured loss pathways.
- Do not infer an economic optimum without cost and revenue data.
- Treat orchard-intercropped upland rice differently from flooded paddy rice.

The methods are based on the README files, package manuals, vignettes, and examples in the cited official repositories. See [references/official-source-index.md](references/official-source-index.md).

## Bundled public dataset

A verified public rice nitrogen-gradient trial dataset is included under [`datasets/rice_awd/`](datasets/rice_awd/PROVENANCE.md). It comes from GeoAI-Sustainability-Lab/Rice-AWD at commit `a8b6c4276aeddbba3ef0b186d339d5e555f628e1`, is licensed CC BY 4.0, and is archived under DOI <https://doi.org/10.5281/zenodo.22121222>. The dataset is an external workflow example and does not represent the Yishizhuang/Yipingu base.

## Project website

Public project page: <https://yanrain587.github.io/agri-fertilizer-analysis/>

The page documents the Skill workflow, verified official sources, the bundled Rice-AWD real trial dataset, data-audit results, and exploratory visualisations. Formal mixed-model inference and diagnostics remain pending until R is installed; no conclusions are reported beyond the evidence limits.
