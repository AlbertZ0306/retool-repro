#!/usr/bin/env bash
# ReTool 正式训练：200 步、每 50 步保存（start.md：max-steps 200、save-every 50），约 ¥224
cd "$(dirname "$0")/.."
bash scripts/launch.sh retool-qwen35-4b-step200 experiments/retool/train.py \
  --max-steps 200 --save-every 50 --run-name retool-qwen35-4b-step200 --swanlab-mode local
