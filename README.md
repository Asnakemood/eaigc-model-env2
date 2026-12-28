# 英文 / 通用分类器 · env2

E-AIGC 论文 AIGC 检测引擎使用的二分类判别模型 `env2` 完整权重镜像。`label=1` 表示 AI 生成，`label=0` 表示人类写作。

| 项目 | 说明 |
| --- | --- |
| 架构 | roberta-base（12 层 / 768 隐层 / 词表 50,265） |
| 任务 | 单标签二分类（BertForSequenceClassification / RobertaForSequenceClassification） |
| 精度 | fp32 |
| 上游 | `yuchuantian/AIGC_detector_env2`（Apache-2.0） |
| 主仓 | [Asnakemood/eaigc](https://github.com/Asnakemood/eaigc)（[Gitee 镜像](https://gitee.com/asnakemood/eaigc)） |

## 为什么拆成分片？

GitHub 单文件上限 **100MB**，Gitee 个人版限制 **单文件 50MB、单仓库 500MB**（且 Git LFS 只对付费企业开放）。完整权重无法作为单个文件入库，因此按 40MiB 切片，附 `install.sh` 一键合并与校验，GitHub 与 Gitee 双端内容一致。

## 安装

```bash
git clone https://github.com/Asnakemood/eaigc-model-env2.git
# 国内访问 GitHub 较慢时可换用镜像：
# git clone https://gitee.com/asnakemood/eaigc-model-env2.git
cd eaigc-model-env2
./install.sh /path/to/eaigc/engine/models
```

脚本会合并分片、校验 sha256，并把配置与词表复制到 `models/env2/`。手动合并等价于：

```bash
mkdir -p /path/to/engine/models/env2
cat env2/pytorch_model.bin.part-* > /path/to/engine/models/env2/pytorch_model.bin
cp env2/*.json env2/vocab.* /path/to/engine/models/env2/   # env2 另有 merges.txt
sha256sum /path/to/engine/models/env2/pytorch_model.bin          # 对照下表
```

完整文件大小与 sha256：

| 项目 | 值 |
| --- | --- |
| 文件 | `pytorch_model.bin` |
| 大小 | 498,660,333 字节 |
| sha256 | `cb66b5a8c6027bbc79c2e27fb27bb759e919b609b60d61cdf158c76c0c608bd6` |
| 分片 | 12 片 × 40MiB（末片除外） |

每个分片与配置文件的校验值见 `SHA256SUMS`。

## 在 E-AIGC 中的位置

英文 / 通用场景分类器（`models/env2`）。Core v1.4 的 A 轴默认只加载 `zhv2`；`env2` 供 `engine/legacy/` 的 v1 六信号引擎处理英文或中英混排文本，以及需要双分类器对照的实验使用。

加载方式由 `engine/core_v2/engine.py` 的 `SlidingClassifier` 负责：`AutoTokenizer` + `AutoModelForSequenceClassification`，`local_files_only=True`，分类头取第 1 类（AI）概率。

## 训练与指标

在英文 / 通用人机配对语料上微调（HC3 英文子集与通用问答），输入上限 514，二分类输出。

它不参与主仓长文指标的默认链路（默认只加载 zhv2），因此不要用主仓指标推断本模型性能。

## 许可与引用

- 本仓库权重与配置：**Apache-2.0**，版权归原作者 `yuchuantian`，此处为开源分发与复现便利而镜像。
- 上游基座：roberta-base（12 层 / 768 隐层 / 词表 50,265）（Apache-2.0）。
- 训练语料含 HC3-Chinese 等 CC BY-SA 4.0 数据，语料许可见主仓 `data/LICENSE-DATA.md`。

```text
AIGC_detector_env2 (yuchuantian), Apache-2.0.
Mirrored for E-AIGC: https://github.com/Asnakemood/eaigc
```

## 局限

- 二分类判别器只回答「这段文字像不像模型生成」，不判断具体模型、不判断抄袭。
- 短文本、翻译稿、模板化写作误报更高；跨领域使用需重新校准阈值。
- 权重为 fp32，CPU 推理约 1.6GB 内存；批量检测请复用同一进程，不要每条请求重新加载。

主仓：https://github.com/Asnakemood/eaigc（Gitee 镜像：https://gitee.com/asnakemood/eaigc）
