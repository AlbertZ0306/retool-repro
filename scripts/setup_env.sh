#!/usr/bin/env bash
# 用国内镜像创建 .venv，并按 requirements-lock.txt 安装与上游 uv.lock 完全一致的版本。
# 用法：bash scripts/setup_env.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"
PY="${PYTHON:-python3.13}"
uv venv --python "$PY" .venv
uv pip install --python .venv/bin/python \
  --index-url https://pypi.tuna.tsinghua.edu.cn/simple \
  --extra-index-url https://mirror.sjtu.edu.cn/pytorch-wheels/cpu \
  --index-strategy unsafe-best-match \
  -r requirements-lock.txt
.venv/bin/python -c 'from importlib.metadata import version as v; print("pytrio", v("pytrio"), "| swanlab", v("swanlab"), "| torch", v("torch"))'
