#!/usr/bin/env bash
# ReTool 冒烟：作者的 20-step 验证跑（start.md 第 2 节），约 ¥23
cd "$(dirname "$0")/.."
bash scripts/launch.sh retool-qwen35-4b-step20 experiments/retool/train.py \
  --max-steps 20 --save-every 5 --run-name retool-qwen35-4b-step20 --swanlab-mode local
