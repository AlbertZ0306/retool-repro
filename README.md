# ReTool 复现（Qwen3.5-4B LoRA，PyTRIO 远程训练）

> 进行中。基于 datawhalechina/agentic-rl-lab 的 ReTool 实现（见 NOTICE），按原作者配置在 PyTRIO 上复现，结果以本人实际运行为准。

## 环境

```bash
PYTHON=python3.13 bash scripts/setup_env.sh   # 国内镜像安装，版本与上游 uv.lock 一致
source scripts/env.sh                         # HF 走 hf-mirror，激活 .venv
trio login                                    # PyTRIO 密钥只写在本地，不入库
```

## 结果

待补。
