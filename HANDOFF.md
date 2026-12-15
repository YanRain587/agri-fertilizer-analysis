# 跨电脑操作与迁移说明

本文件记录用户原始要求、已经完成的本地操作、当前 GitHub 状态，以及把本压缩包复制到另一台电脑后继续操作的步骤。

## 1. 用户原始需求摘要

1. 研究方向：基于宜施壮公司所属宜品贡农业生产合作社基地，研发用于水稻或油菜的新型肥料，并建立数据分析工作流。
2. 需要适合高水平论文和软件方法学的文献、软件文档与 GitHub 仓库。
3. 需要把官方仓库文档保存到本地，并据此创建个人 Codex Skill。
4. Skill 必须覆盖：
   - 数据预处理；
   - 数据探索；
   - 数据分析与可视化；
   - 试验设计和混合模型；
   - 新型肥料用量响应与养分利用效率；
   - 基于可检验证据形成研究结论。
5. Skill 必须保存在个人用户目录，运行其他分析项目时可以访问。
6. 后续希望把全部内容放入 GitHub 仓库，在其他电脑上继续查看和操作。
7. 用户最终指定 GitHub 账号为 `YanRain587`，并要求只考虑网页版或跨电脑复制，不要求在本机下载 Git 工具。

## 2. 已完成的本地操作

### 官方资料检查

已下载并检查以下官方仓库文档快照：

- `cran/agriTutorial`
- `adriancorrendo/soiltestcorr`
- `femiguez/nlraa`
- `lme4/lme4`
- `rvlenth/emmeans`
- `florianhartig/DHARMa`
- `cran/SpATS`
- `NEPEM-UFSC/metan`
- `jslefche/piecewiseSEM`
- `wviechtb/metafor`
- `ropensci/targets`
- `carob-data/carob`
- `carob-data/carobiner`

这些第三方仓库源码没有直接打包进本压缩包，以避免转载整套第三方代码和许可证。压缩包附有 `scripts/fetch_official_docs.ps1`，可在另一台电脑按需重新下载。

### Skill 创建与安装

已创建个人 Skill：

```text
agri-fertilizer-analysis
```

在当前电脑上安装到：

```text
C:\Users\admin\.agents\skills\agri-fertilizer-analysis
```

Codex 已在新会话中识别出该 Skill，名称为 `agri-fertilizer-analysis`。

### 已生成内容

- `SKILL.md`：Skill 入口、自动触发范围和不可违反的分析规则。
- `agents/openai.yaml`：界面显示名称、简介和默认调用提示。
- `references/workflow.md`：完整分析流程与阶段检查。
- `references/data-schema.md`：统一字段、中文列名候选、单位转换和派生指标。
- `references/analysis-models.md`：根据官方示例整理的设计与统计模型。
- `references/visualization.md`：探索图和模型结果图规范。
- `references/conclusion-rules.md`：证据 A/B/C 分级、结论措辞和限制。
- `references/project-context.md`：宜施壮/Yan品贡基地的公开背景与研究边界。
- `references/official-source-index.md`：官方仓库、关键文件和本地获取方法。
- 8 个 R 脚本：
  - `check_environment.R`
  - `install_dependencies.R`
  - `audit_trial_data.R`
  - `prepare_trial_data.R`
  - `explore_trial_data.R`
  - `model_treatment_effects.R`
  - `fit_fertilizer_response.R`
  - `fit_soil_test_calibration.R`
- 1 个 PowerShell 文档获取脚本：
  - `fetch_official_docs.ps1`

### 验证记录

- 8 个 R 脚本均通过语法解析。
- 数据审计脚本和字段预处理脚本已使用测试数据实际运行。
- 区组标识保留、候选字段映射、缺失检查、单位/字段转换和清洗日志均正常。
- `SKILL.md` 的 YAML 前置元数据、名称和描述通过结构检查。
- 所有相对参考文件链接均存在。
- 没有未完成 TODO 或占位标记。
- 已安装版本与验证过的源目录内容一致。

### 当前 R 环境

当前电脑可用 R 4.6.1，但以下依赖尚未安装：

- 核心：`lme4`、`lmerTest`、`emmeans`、`DHARMa`、`ggplot2`
- 扩展：`SpATS`、`metan`、`soiltestcorr`、`nlraa`、`piecewiseSEM`、`metafor`、`targets`、`tidyverse`

Quarto 可执行程序也未检测到。

## 3. GitHub 当前状态

目标仓库：

```text
https://github.com/YanRain587/agri-fertilizer-analysis
```

当前可见性：公开（Public）。

截至 2026-12-15 更新：

- 远程仓库已创建并启用 `main` 分支；
- 已完成首次推送，仓库包含 Skill 文档、R 脚本、官方资料获取脚本和 Rice-AWD 真实水稻试验数据；
- 本机项目目录为 `E:\agri-fertilizer-analysis`，已初始化 Git 并将 `origin` 指向上述仓库；
- Codex 通过 `C:\Users\86155\.agents\skills\agri-fertilizer-analysis` 的目录联接访问 E 盘项目，Skill 文件实际保存在 E 盘；
- 本机未下载或安装 R；后续建模时需要先安装 R 和所需 R 包。

### 已随仓库收录的公开数据

`datasets/rice_awd/` 收录了来自 `GeoAI-Sustainability-Lab/Rice-AWD` 的真实水稻裂区试验数据，固定到提交 `a8b6c4276aeddbba3ef0b186d339d5e555f628e1`，数据许可为 CC BY 4.0。数据来源、SHA-256 校验值和使用边界见 `datasets/rice_awd/PROVENANCE.md`。

## 4. 在另一台电脑安装 Skill

1. 解压压缩包。
2. 把 `agri-fertilizer-analysis` 文件夹复制到当前用户目录：

### Windows PowerShell

```powershell
$Target = Join-Path $HOME ".agents\skills\agri-fertilizer-analysis"
New-Item -ItemType Directory -Force (Split-Path $Target) | Out-Null
Copy-Item -Recurse -Force ".\agri-fertilizer-analysis" $Target
```

### macOS or Linux

```bash
mkdir -p "$HOME/.agents/skills"
cp -R ./agri-fertilizer-analysis "$HOME/.agents/skills/agri-fertilizer-analysis"
```

3. 打开新的 Codex 会话。
4. 显式调用：

```text
$agri-fertilizer-analysis
```

## 5. 在另一台电脑检查 R 环境

Windows 示例：

```powershell
Rscript "$HOME/.agents/skills/agri-fertilizer-analysis/scripts/check_environment.R"
```

安装完整依赖：

```powershell
Rscript "$HOME/.agents/skills/agri-fertilizer-analysis/scripts/install_dependencies.R" --extended
```

如果 `Rscript` 不在 PATH 中，请使用该电脑实际 R 安装目录下的 `bin\Rscript.exe`。

## 6. 在另一台电脑获取官方文档

```powershell
& "$HOME/.agents/skills/agri-fertilizer-analysis/scripts/fetch_official_docs.ps1"
```

或：

```powershell
pwsh "$HOME/.agents/skills/agri-fertilizer-analysis/scripts/fetch_official_docs.ps1"
```

下载结果进入 Skill 目录旁的 `official-docs/`。此步骤是查阅上游 README、vignette 和函数示例所需，不是运行核心脚本的必需前置条件。

## 7. 在另一台电脑完成 GitHub 推送

请使用 `YanRain587` 登录 GitHub，不要把密码或访问令牌写入任何文件或聊天记录。

### 方法 A：另一台电脑已有 Git

在解压后的 `agri-fertilizer-analysis` 文件夹中运行：

```bash
git init -b main
git add .
git commit -m "Initial release of agri-fertilizer-analysis skill"
git remote add origin https://github.com/YanRain587/agri-fertilizer-analysis.git
git push -u origin main
```

如果远程仓库已在网页版创建，跳过创建步骤。推送时通过浏览器或系统凭据窗口登录 `YanRain587`。

### 方法 B：只使用 GitHub 网页版

1. 登录 `YanRain587`。
2. 打开 `https://github.com/new`。
3. 仓库名填写 `agri-fertilizer-analysis`。
4. 选择 Private。
5. 不初始化 README，点击 Create repository。
6. 在空仓库页面选择“uploading an existing file”。
7. 将解压后 `agri-fertilizer-analysis` 文件夹内部的以下项目上传：
   - `SKILL.md`
   - `README.md`
   - `HANDOFF.md`
   - `.gitignore`
   - `agents/`
   - `references/`
   - `scripts/`
8. 提交信息可填写：

```text
Initial release of agri-fertilizer-analysis skill
```

## 8. 运行分析项目的推荐顺序

```bash
Rscript scripts/check_environment.R
Rscript scripts/audit_trial_data.R --input data/raw/trial.csv --output-dir outputs/00_audit
Rscript scripts/prepare_trial_data.R --input data/raw/trial.csv --mapping data/mappings/trial_map.csv --output-dir data/processed
Rscript scripts/explore_trial_data.R --input data/processed/analysis_ready.csv --response yield --treatment treatment --block block --output-dir outputs/10_eda
Rscript scripts/model_treatment_effects.R --input data/processed/analysis_ready.csv --formula "yield ~ treatment + (1|block)" --emmeans "~ treatment" --output-dir outputs/20_models/yield
Rscript scripts/fit_fertilizer_response.R --input data/processed/analysis_ready.csv --x N_fertilizer --y yield --output-dir outputs/30_response/yield
```

在输出结论前，必须先阅读：

- `references/workflow.md`
- `references/analysis-models.md`
- `references/conclusion-rules.md`

## 9. 重要研究边界

- 公开资料显示宜品贡基地包含橘园行间旱稻—油菜接茬场景，不应自动当作普通连作稻田或常规大田油菜试验。
- 若记录树龄、距树行距离、遮阴、灌溉位置等变量，应在模型中作为设计信息、协变量或诊断依据保留。
- 没有等养分对照时，不能区分养分总量效应与肥料剂型效应。
- 没有零氮等匹配对照时，不能随意计算依赖零处理基准的氮肥效率。
- 没有实测排放、氨挥发、径流或淋溶时，不能宣称已经验证环境风险降低。
- 没有肥料、人工、机械、运输、产品收益数据时，不能给出经济最佳用量。
- 非显著结果不能写成“等效”或“无效”。
- 模型公式必须由真实随机化结构决定，不能为了得到显著结果调整随机效应。
