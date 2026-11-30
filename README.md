# ReTool 复现：Qwen3.5-4B LoRA 上的代码解释器交织工具调用 RL

按 [datawhalechina/agentic-rl-lab](https://github.com/datawhalechina/agentic-rl-lab)（commit c5279d3）中 ReTool 章节的原配置，在 [PyTRIO](https://pytrio.cn/) 远程训练上完整复现一遍。原论文：[ReTool: Reinforcement Learning for Strategic Tool Use in LLMs](https://arxiv.org/abs/2504.11536)。

- 模型在数学推理中通过原生 `<tool_call>` 调用本地 Python 沙箱、读回输出后继续推理；奖励只看最终答案对错（对 +1，错或格式非法 −1）。
- 训练：Qwen3.5-4B LoRA rank 32，DAPO-Math-17k，每步 8 题 × 8 条轨迹，轨迹预算 8k token，最多 4 次代码调用，GRPO 组内中心化优势 + PPO-clip（0.8 / 1.28），lr 4e-5，seed 42，共 200 步。
- 评测：AIME 2025 30 题 × 12 次采样，T=1.0、top_p=0.7，与训练同预算。

代码来源、许可证和本仓库对上游的改动见 [NOTICE](NOTICE)。训练算法与超参数没有任何改动。

## 结果

![checkpoint evaluation](results/checkpoint_avg_pass_format.png)

| Checkpoint | Average@12 | Pass@12 | 格式合规 | 原实现 Average@12 / Pass@12 / 格式合规 |
|---|---|---|---|---|
| Base | 25.6% | 40.0% | 27.8% | 23.6% / 50.0% / 25.8% |
| Step 20 | 34.4% | 66.7% | 63.3% | 32.2% / 63.3% / 36.7% |
| Step 50 | 42.2% | 56.7% | 54.7% | 41.1% / 63.3% / 52.8% |
| Step 100 | 43.1% | 63.3% | 65.3% | 44.7% / 66.7% / 57.8% |
| Step 150 | 42.5% | 66.7% | 58.3% | 46.1% / 73.3% / 70.8% |
| Step 200 | 41.4% | 66.7% | 77.5% | 47.5% / 63.3% / 76.1% |

Step 20 来自单独的 20 步验证 run（[runs/retool-qwen35-4b-step20](runs/retool-qwen35-4b-step20)），其余来自 200 步正式 run（[runs/retool-qwen35-4b-step200](runs/retool-qwen35-4b-step200)）。完整数值见 [results/eval_summary.json](results/eval_summary.json)，分析见 [results/formal_200step.md](results/formal_200step.md)。

![training curves](results/train_curves.png)

**主要观察**

- 前 50 步与原实现一致：Average@12 25.6% → 42.2%（原实现 23.6% → 41.1%）。
- 50 步后主指标进入平台，Step 50–200 在 41–43% 之间；原实现继续升到 47.5%。训练期答对率同样在约 50 步后稳定在 0.6 左右（原实现 200 步时约 0.6）。
- 格式合规与 Pass@12 达到原实现水平：Step 200 格式合规 77.5%、Pass@12 66.7%。
- 每条轨迹的代码调用次数先升到约 2 次、在约 50 步回落到 1.5 次、100 步后再回到约 2 次。
- 第 108、149 步的 64 条轨迹组内奖励全部相同，GRPO 优势全为 0，该步没有梯度（日志记为 `loss_mean=skipped`）。
- 局限：30 题 × 12 次采样的单次评测抽样误差约 ±2.6pp，本复现与原实现都是单 seed 单次训练，后段的差距不足以判断两次训练存在系统差异。

**成本与耗时**：200 步训练 10.2 小时（平均约 184 s/步），PyTRIO 账单合计 ¥188.34（200 步训练 + 4 次 checkpoint 评测）。

## 复现步骤

```bash
PYTHON=python3.13 bash scripts/setup_env.sh   # 国内镜像安装，版本与上游 uv.lock 一致
source scripts/env.sh                         # HuggingFace 走 hf-mirror，激活 .venv
trio login                                    # PyTRIO 凭据只存本地 ~/.pytrio

python experiments/retool/prepare_data.py     # DAPO-Math-17k（可先把 parquet 放到 datasets/raw/）
python experiments/opsd/00-datasets.py --only aime25

bash scripts/smoke.sh                         # 20 步验证
bash scripts/train.sh                         # 200 步正式训练，日志与元信息写入 runs/<run-name>/
bash scripts/eval.sh base                     # 评测 Base
bash scripts/eval.sh step50 'trio://<run>/sampler_weights/retool-qwen35-4b-step200-step-50-weights'
python experiments/retool/analysis.py --output results/checkpoint_avg_pass_format.png
```

## 目录

```
experiments/retool/   上游 ReTool 代码（仅 sandbox.py 有一处安全改动，见 NOTICE）
experiments/opsd/     上游 AIME25 数据下载脚本
scripts/              环境安装、启动、评测脚本（参数与上游 start.md 一致）
runs/<run-name>/      每次运行的命令、git 版本与完整日志
results/              评测汇总、对比图与分析
```

## 许可证

Apache License 2.0，沿用上游，见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)。
