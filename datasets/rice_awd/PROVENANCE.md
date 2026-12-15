# Rice-AWD 数据集来源与使用说明

本目录收录一份可在 GitHub 公开检索并核验的真实田间试验数据集，用于演示和验证本 Skill 的水稻氮肥响应分析流程。

## 上游来源

- GitHub 仓库：<https://github.com/GeoAI-Sustainability-Lab/Rice-AWD>
- 固定提交：`a8b6c4276aeddbba3ef0b186d339d5e555f628e1`
- 数据集 DOI：<https://doi.org/10.5281/zenodo.22121222>
- 引用元数据版本：1.0.1（2026-08-27）
- 获取日期：2026-12-15（Asia/Shanghai）
- 数据许可：Creative Commons Attribution 4.0 International（CC BY 4.0），见 `LICENSE-DATA`
- 上游代码许可：MIT（本目录未收录上游代码）

## 纳入文件

| 文件 | 内容 |
|---|---|
| `analysis_ready.csv` | 112 个小区、61 个字段的水稻试验记录 |
| `README.md` | 上游数据字典、字段单位和测量说明 |
| `LICENSE-DATA` | CC BY 4.0 数据许可说明 |
| `CITATION.cff` | 上游作者提供的引用元数据 |

## 文件校验

以下 SHA-256 对应上游提交 `a8b6c4276aeddbba3ef0b186d339d5e555f628e1` 的原始文件字节：

```text
2C5DD63EBA68AA7124ABE184E72E8BE4698BC3F53C8E056D0C9CFFD8E227826D  analysis_ready.csv
F55A1BF517C27A24AE2E7CA116BC3BE1D78B225955313050D98E3919CC39E502  README.md
DB8B996A929EADFFFE523D60FDFFF73CFBD0C128FEBED86E26291FD34245B050  LICENSE-DATA
69916B0FFE64A68BC7180C8CFB9180A99EF8AE62B2BC77663E3B56D145F1120C  CITATION.cff
```

## 试验概要

- 地点：台湾省台中市雾峰区，台湾农业试验所农场
- 年份：2019–2022，共 4 年
- 季别：每年第一季与第二季，共 8 个 Year × Season 环境
- 品种：Tainung 71 水稻
- 水分处理：持续淹水（CP）与干湿交替（AWD）
- 氮肥处理：`Fertilizer_N`，单位 kg N/ha
- 小区记录：112 行；`Block` 为裂区主区标识，`Replicate` 为环境内重复编号
- 主要产量字段：`Corrected_Yield`，单位 kg/ha，按 13% 含水率校正
- 关键设计字段 `Env`、`Water`、`Block`、`Fertilizer_N`、`Corrected_Yield` 均无缺失

实际数据中的氮肥水平随年份变化：

- 2019–2020：80、120、160、200 kg N/ha；每个环境 × 水分处理 × 氮水平有 2 个重复
- 2021–2022：80、100、120、140、160、200 kg N/ha；每个环境 × 水分处理 × 氮水平有 1 个重复

上游数据字典的文字概述只列出 80、120、160、200 四个水平；以上分布是按所收录 CSV 逐行核对得到的实际结构。后续建模必须先按年份检查设计，不能把全部年份假定为完全相同的处理数或重复数。

## 使用边界

1. 这份数据仅作为公开真实试验案例，不属于宜施壮/宜品贡合作社试验，也不代表柑橘园行间套作环境。
2. 最低施氮量为 80 kg N/ha，没有零氮对照，因此不能估计依赖零氮基线的 AE-N、RE-N 或 PE-N；可以估计基于施氮量的 PFP-N，但必须注明其基线含义。
3. 品质字段仅覆盖 2019–2021 的 88 条记录；涉及品质分析时应明确分析子集。
4. 上游 README 说明本试验为裂区设计，`Block` 是主区标识。后续模型必须根据真实的随机化结构指定随机效应，并先检查水分处理、氮水平、年份和重复之间的层级关系。

